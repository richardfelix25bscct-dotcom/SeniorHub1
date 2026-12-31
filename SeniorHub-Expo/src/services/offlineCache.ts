import AsyncStorage from '@react-native-async-storage/async-storage';

import type {
  EligibilityResponse,
  LanguageCode,
  SchemeDetail,
  SchemeListResponse,
} from '../types/api';

const CACHE_KEYS = {
  schemesList: (lang: LanguageCode) => `sh_rn_schemes_${lang}_v1`,
  schemeDetail: (id: string, lang: LanguageCode) => `sh_rn_scheme_${id}_${lang}_v1`,
  lastEligibility: (lang: LanguageCode) => `sh_rn_eligibility_${lang}_v1`,
};

async function writeJson<T>(key: string, value: T): Promise<void> {
  try {
    await AsyncStorage.setItem(key, JSON.stringify(value));
  } catch {
    // Cache writes are best-effort and must not break UI flows.
  }
}

async function readJson<T>(key: string): Promise<T | null> {
  try {
    const raw = await AsyncStorage.getItem(key);
    if (!raw) return null;
    return JSON.parse(raw) as T;
  } catch {
    return null;
  }
}

export const offlineCache = {
  saveSchemesList: (lang: LanguageCode, data: SchemeListResponse) =>
    writeJson(CACHE_KEYS.schemesList(lang), data),
  loadSchemesList: (lang: LanguageCode) =>
    readJson<SchemeListResponse>(CACHE_KEYS.schemesList(lang)),

  saveSchemeDetail: (lang: LanguageCode, detail: SchemeDetail) =>
    writeJson(CACHE_KEYS.schemeDetail(detail.id, lang), detail),
  loadSchemeDetail: (id: string, lang: LanguageCode) =>
    readJson<SchemeDetail>(CACHE_KEYS.schemeDetail(id, lang)),

  saveLastEligibility: (lang: LanguageCode, data: EligibilityResponse) =>
    writeJson(CACHE_KEYS.lastEligibility(lang), data),
  loadLastEligibility: (lang: LanguageCode) =>
    readJson<EligibilityResponse>(CACHE_KEYS.lastEligibility(lang)),
};
