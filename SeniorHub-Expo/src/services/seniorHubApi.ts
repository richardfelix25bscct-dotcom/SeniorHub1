import { API_CONFIG } from '../config/apiConfig';
import {
  evaluateEligibilityLocally,
  OFFLINE_SCHEMES,
  toSchemeSummary,
} from '../data/offlineFallback';
import type {
  ApiErrorBody,
  ApiResult,
  EligibilityRequest,
  EligibilityResponse,
  LanguageCode,
  SchemeCategory,
  SchemeDetail,
  SchemeListResponse,
  SchemeSummary,
} from '../types/api';
import { offlineCache } from './offlineCache';

export class SeniorHubApiError extends Error {
  readonly status: number;
  readonly code: string;
  readonly requestId?: string | null;

  constructor(message: string, status: number, code = 'API_ERROR', requestId?: string | null) {
    super(message);
    this.name = 'SeniorHubApiError';
    this.status = status;
    this.code = code;
    this.requestId = requestId;
  }
}

async function fetchWithTimeout(url: string, init?: RequestInit): Promise<Response> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), API_CONFIG.timeoutMs);
  try {
    return await fetch(url, {
      ...init,
      signal: controller.signal,
      headers: {
        Accept: 'application/json',
        ...(init?.body ? { 'Content-Type': 'application/json' } : {}),
        ...(init?.headers ?? {}),
      },
    });
  } finally {
    clearTimeout(timer);
  }
}

async function requestJson<T>(path: string, init?: RequestInit): Promise<T> {
  const url = `${API_CONFIG.baseUrl}${API_CONFIG.apiPrefix}${path}`;
  let response: Response;
  try {
    response = await fetchWithTimeout(url, init);
  } catch (err) {
    const isTimeout = err instanceof Error && err.name === 'AbortError';
    throw new SeniorHubApiError(
      isTimeout
        ? 'The server took too long to respond.'
        : 'Cannot reach the SeniorHub server. Check your connection.',
      0,
      isTimeout ? 'TIMEOUT' : 'NETWORK_ERROR',
    );
  }

  if (!response.ok) {
    let errorBody: ApiErrorBody | null = null;
    try {
      const parsed = (await response.json()) as { error?: ApiErrorBody };
      errorBody = parsed.error ?? null;
    } catch {
      // Non-JSON error body
    }
    throw new SeniorHubApiError(
      errorBody?.message ?? `Request failed with status ${response.status}.`,
      response.status,
      errorBody?.code ?? 'HTTP_ERROR',
      errorBody?.request_id,
    );
  }

  return (await response.json()) as T;
}

function filterSummaries(
  items: SchemeSummary[],
  category?: SchemeCategory,
  q?: string,
): SchemeSummary[] {
  const tokens = (q ?? '').trim().toLowerCase().split(/\s+/).filter(Boolean);
  return items.filter((item) => {
    if (category && item.category !== category) return false;
    if (tokens.length === 0) return true;
    const haystack = `${item.title} ${item.provider} ${item.category_label} ${item.summary} ${item.benefits}`.toLowerCase();
    return tokens.every((t) => haystack.includes(t));
  });
}

export async function fetchSchemes(params: {
  category?: SchemeCategory;
  q?: string;
  lang?: LanguageCode;
}): Promise<ApiResult<SchemeListResponse>> {
  const lang: LanguageCode = params.lang ?? 'en';
  const query = new URLSearchParams({ lang });
  if (params.category) query.set('category', params.category);
  if (params.q?.trim()) query.set('q', params.q.trim());

  try {
    const live = await requestJson<SchemeListResponse>(`/schemes?${query.toString()}`);
    // Cache full unfiltered response per language for reliable offline browsing.
    if (!params.category && !params.q?.trim()) {
      await offlineCache.saveSchemesList(lang, live);
    }
    return { data: live, source: 'live' };
  } catch (err) {
    const cached = await offlineCache.loadSchemesList(lang);
    const reason = err instanceof SeniorHubApiError ? err.message : 'Server unavailable.';
    if (cached) {
      const items = filterSummaries(cached.items, params.category, params.q);
      return {
        data: { ...cached, total: items.length, items },
        source: 'cache',
        notice: `${reason} Showing saved offline copy.`,
      };
    }

    const fallbackItems = filterSummaries(
      OFFLINE_SCHEMES.map(toSchemeSummary),
      params.category,
      params.q,
    );
    return {
      data: {
        total: fallbackItems.length,
        limit: 50,
        offset: 0,
        lang,
        items: fallbackItems,
        data_notice: 'Offline bundled sample schemes shown.',
      },
      source: 'bundled',
      notice: `${reason} Showing built-in offline sample schemes.`,
    };
  }
}

export async function fetchSchemeDetail(
  schemeId: string,
  lang: LanguageCode = 'en',
): Promise<ApiResult<SchemeDetail>> {
  try {
    const detail = await requestJson<SchemeDetail>(
      `/schemes/${encodeURIComponent(schemeId)}?lang=${lang}`,
    );
    await offlineCache.saveSchemeDetail(lang, detail);
    return { data: detail, source: 'live' };
  } catch (err) {
    // Re-throw real 404/422 validation errors rather than masking them with fallback data.
    if (err instanceof SeniorHubApiError && err.status >= 400 && err.status < 500) {
      throw err;
    }
    const reason = err instanceof SeniorHubApiError ? err.message : 'Server unavailable.';
    const cached = await offlineCache.loadSchemeDetail(schemeId, lang);
    if (cached) {
      return {
        data: cached,
        source: 'cache',
        notice: `${reason} Showing saved offline details.`,
      };
    }
    const bundled = OFFLINE_SCHEMES.find((s) => s.id === schemeId);
    if (bundled) {
      return {
        data: bundled,
        source: 'bundled',
        notice: `${reason} Showing built-in offline details.`,
      };
    }
    throw new SeniorHubApiError('Scheme details are unavailable offline.', 503, 'OFFLINE_UNAVAILABLE');
  }
}

export async function checkEligibility(
  payload: EligibilityRequest,
): Promise<ApiResult<EligibilityResponse>> {
  try {
    const response = await requestJson<EligibilityResponse>('/eligibility/check', {
      method: 'POST',
      body: JSON.stringify(payload),
    });
    await offlineCache.saveLastEligibility(payload.lang, response);
    return { data: response, source: 'live' };
  } catch (err) {
    // Surface 4xx validation errors directly so the user can fix invalid input.
    if (err instanceof SeniorHubApiError && err.status >= 400 && err.status < 500) {
      throw err;
    }
    const reason = err instanceof SeniorHubApiError ? err.message : 'Server unavailable.';
    const cachedList = await offlineCache.loadSchemesList(payload.lang);
    // Load any cached full scheme details to evaluate locally; fall back to bundled rules.
    const candidates: SchemeDetail[] = [];
    if (cachedList) {
      for (const summary of cachedList.items) {
        const detail = await offlineCache.loadSchemeDetail(summary.id, payload.lang);
        if (detail) candidates.push(detail);
      }
    }
    const sourceSchemes = candidates.length > 0 ? candidates : OFFLINE_SCHEMES;
    const localResult = evaluateEligibilityLocally(sourceSchemes, payload);
    return {
      data: localResult,
      source: candidates.length > 0 ? 'cache' : 'bundled',
      notice: `${reason} Evaluated offline using ${
        candidates.length > 0 ? 'cached' : 'built-in sample'
      } rules.`,
    };
  }
}
