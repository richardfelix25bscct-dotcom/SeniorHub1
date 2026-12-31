export type LanguageCode = 'en' | 'ta';

export type SchemeCategory = 'pension' | 'healthcare' | 'travel' | 'other';

export type IncomeBracket = 'below_limit' | 'above_limit' | 'unsure';

export type EligibilityCriterion =
  | 'min_age'
  | 'gov_id'
  | 'low_income'
  | 'bank_account'
  | 'local_residency'
  | 'prescription'
  | 'utility_holder';

export type DataSource = 'live' | 'cache' | 'bundled';

export interface ApiResult<T> {
  data: T;
  source: DataSource;
  notice?: string;
}

export interface ApiErrorBody {
  code: string;
  message: string;
  details?: { field?: string; reason?: string; type?: string; value?: unknown }[];
  request_id?: string | null;
}

export interface SchemeApplicationLink {
  label: string;
  url: string;
}

export interface EligibilityRules {
  min_age: number;
  requires_gov_id: boolean;
  requires_low_income: boolean;
  requires_bank_account: boolean;
  requires_local_residency: boolean;
  requires_prescription: boolean;
  requires_utility_holder: boolean;
}

export interface SchemeSummary {
  id: string;
  title: string;
  category: SchemeCategory;
  category_label: string;
  provider: string;
  summary: string;
  benefits: string;
  min_age: number;
  required_documents_count: number;
}

export interface SchemeDetail {
  id: string;
  title: string;
  category: SchemeCategory;
  category_label: string;
  provider: string;
  summary: string;
  benefits: string;
  eligibility_summary: string;
  conditions: string[];
  required_documents: string[];
  required_document_keys: string[];
  application_links: SchemeApplicationLink[];
  min_age: number;
  eligibility_rules: EligibilityRules;
}

export interface SchemeListResponse {
  total: number;
  limit: number;
  offset: number;
  lang: LanguageCode;
  items: SchemeSummary[];
  data_notice: string;
}

export interface CriterionEvaluation {
  code: EligibilityCriterion;
  label: string;
}

export interface EligibilityRequest {
  age: number;
  income_bracket: IncomeBracket;
  has_gov_id: boolean;
  has_bank_account: boolean;
  is_local_resident: boolean;
  has_prescription: boolean;
  has_utility_in_name: boolean;
  category?: SchemeCategory;
  lang: LanguageCode;
}

export interface EligibilityResultItem {
  scheme: SchemeSummary;
  is_potentially_suitable: boolean;
  matched_criteria: CriterionEvaluation[];
  unmet_criteria: CriterionEvaluation[];
}

export interface EligibilityResponse {
  lang: LanguageCode;
  age: number;
  total_evaluated: number;
  suitable_count: number;
  suitable_schemes: EligibilityResultItem[];
  other_schemes: EligibilityResultItem[];
  disclaimer: string;
}
