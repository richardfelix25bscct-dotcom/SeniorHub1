import type {
  CriterionEvaluation,
  EligibilityCriterion,
  EligibilityRequest,
  EligibilityResponse,
  EligibilityResultItem,
  LanguageCode,
  SchemeCategory,
  SchemeDetail,
  SchemeSummary,
} from '../types/api';

const CATEGORY_LABELS: Record<LanguageCode, Record<SchemeCategory, string>> = {
  en: {
    pension: 'Pension',
    healthcare: 'Health-Care',
    travel: 'Travel',
    other: 'Other Benefits',
  },
  ta: {
    pension: 'ஓய்வூதியம்',
    healthcare: 'மருத்துவம்',
    travel: 'பயணம்',
    other: 'பிற பலன்கள்',
  },
};

export const OFFLINE_SCHEMES: SchemeDetail[] = [
  {
    id: 'scheme_pension_1',
    title: 'Old Age Monthly Pension Scheme',
    category: 'pension',
    category_label: 'Pension',
    provider: 'Social Welfare Department (Sample)',
    summary: 'Direct monthly income support for eligible older adults aged 60 and above.',
    benefits: 'Monthly stipend transferred directly to the linked bank account.',
    eligibility_summary: 'Age 60+ with verified residency and annual income within the program limit.',
    conditions: [
      'Applicant must maintain an active single or joint bank account.',
      'Annual life verification may be required to continue payouts.',
    ],
    required_documents: ['Identity Proof', 'Age Proof', 'Address Proof', 'Bank Details'],
    required_document_keys: ['Identity Proof', 'Age Proof', 'Address Proof', 'Bank Details'],
    application_links: [
      { label: 'Official Pension Portal (Sample)', url: 'https://example.gov/senior-pension-apply' },
    ],
    min_age: 60,
    eligibility_rules: {
      min_age: 60,
      requires_gov_id: true,
      requires_low_income: true,
      requires_bank_account: true,
      requires_local_residency: true,
      requires_prescription: false,
      requires_utility_holder: false,
    },
  },
  {
    id: 'scheme_health_1',
    title: 'Senior Health Coverage Card',
    category: 'healthcare',
    category_label: 'Health-Care',
    provider: 'Public Health Department (Sample)',
    summary: 'Annual hospitalization and diagnostic coverage at empanelled clinics and hospitals.',
    benefits: 'Cashless inpatient care and subsidized annual preventive check-ups.',
    eligibility_summary: 'Age 60+ with valid government ID and registered family details.',
    conditions: [
      'Cashless benefits apply only at network/empanelled hospitals.',
      'Pre-existing condition coverage follows scheme waiting-period terms.',
    ],
    required_documents: ['Identity Proof', 'Age Proof', 'Address Proof'],
    required_document_keys: ['Identity Proof', 'Age Proof', 'Address Proof'],
    application_links: [
      { label: 'Health Card Registration (Sample)', url: 'https://example.gov/senior-health-card' },
    ],
    min_age: 60,
    eligibility_rules: {
      min_age: 60,
      requires_gov_id: true,
      requires_low_income: false,
      requires_bank_account: false,
      requires_local_residency: true,
      requires_prescription: false,
      requires_utility_holder: false,
    },
  },
  {
    id: 'scheme_travel_1',
    title: 'Senior Transit Fare Concession',
    category: 'travel',
    category_label: 'Travel',
    provider: 'Regional Transport Authority (Sample)',
    summary: 'Discounted local bus, metro, and commuter rail passes for seniors.',
    benefits: 'Concessional monthly passes and priority seating on public transit.',
    eligibility_summary: 'Age 60+ with verified age and local residency proof.',
    conditions: [
      'Pass is non-transferable and valid only for the named holder.',
      'Must carry original ID card when requested during inspection.',
    ],
    required_documents: ['Identity Proof', 'Age Proof', 'Address Proof'],
    required_document_keys: ['Identity Proof', 'Age Proof', 'Address Proof'],
    application_links: [
      { label: 'Apply for Senior Transit Pass (Sample)', url: 'https://example.gov/senior-transit-pass' },
    ],
    min_age: 60,
    eligibility_rules: {
      min_age: 60,
      requires_gov_id: true,
      requires_low_income: false,
      requires_bank_account: false,
      requires_local_residency: true,
      requires_prescription: false,
      requires_utility_holder: false,
    },
  },
  {
    id: 'scheme_other_1',
    title: 'Utility Bill Relief Rebate',
    category: 'other',
    category_label: 'Other Benefits',
    provider: 'Municipal Services Board (Sample)',
    summary: 'Seasonal electricity and water bill rebate for qualifying senior households.',
    benefits: 'Automatic billing credit applied directly to eligible utility accounts.',
    eligibility_summary: 'Age 65+ residing at the registered service address.',
    conditions: [
      'Utility connection must be registered under the applicant or spouse name.',
      'Applies to one primary residential address per household.',
    ],
    required_documents: ['Identity Proof', 'Address Proof', 'Age Proof'],
    required_document_keys: ['Identity Proof', 'Address Proof', 'Age Proof'],
    application_links: [
      { label: 'Utility Rebate Application (Sample)', url: 'https://example.gov/utility-relief-apply' },
    ],
    min_age: 65,
    eligibility_rules: {
      min_age: 65,
      requires_gov_id: true,
      requires_low_income: true,
      requires_bank_account: false,
      requires_local_residency: true,
      requires_prescription: false,
      requires_utility_holder: true,
    },
  },
];

export function toSchemeSummary(detail: SchemeDetail): SchemeSummary {
  return {
    id: detail.id,
    title: detail.title,
    category: detail.category,
    category_label: detail.category_label,
    provider: detail.provider,
    summary: detail.summary,
    benefits: detail.benefits,
    min_age: detail.min_age,
    required_documents_count: detail.required_documents.length,
  };
}

export function getCategoryLabel(category: SchemeCategory, lang: LanguageCode): string {
  return CATEGORY_LABELS[lang][category];
}

function criterionLabel(code: EligibilityCriterion, minAge: number): string {
  switch (code) {
    case 'min_age':
      return `Age ${minAge}+`;
    case 'gov_id':
      return 'Valid government ID & age proof';
    case 'low_income':
      return 'Income within scheme limit';
    case 'bank_account':
      return 'Active bank account';
    case 'local_residency':
      return 'Local residency';
    case 'prescription':
      return 'Valid doctor prescription';
    case 'utility_holder':
      return 'Utility bill in applicant/spouse name';
  }
}

export function evaluateEligibilityLocally(
  schemes: SchemeDetail[],
  input: EligibilityRequest,
): EligibilityResponse {
  const relevant = input.category
    ? schemes.filter((s) => s.category === input.category)
    : schemes;

  const evaluate = (scheme: SchemeDetail): EligibilityResultItem => {
    const matched: CriterionEvaluation[] = [];
    const unmet: CriterionEvaluation[] = [];
    const check = (ok: boolean, code: EligibilityCriterion) => {
      const entry = { code, label: criterionLabel(code, scheme.min_age) };
      if (ok) matched.push(entry);
      else unmet.push(entry);
    };

    const r = scheme.eligibility_rules;
    check(input.age >= r.min_age, 'min_age');
    if (r.requires_gov_id) check(input.has_gov_id, 'gov_id');
    if (r.requires_low_income) check(input.income_bracket === 'below_limit', 'low_income');
    if (r.requires_bank_account) check(input.has_bank_account, 'bank_account');
    if (r.requires_local_residency) check(input.is_local_resident, 'local_residency');
    if (r.requires_prescription) check(input.has_prescription, 'prescription');
    if (r.requires_utility_holder) check(input.has_utility_in_name, 'utility_holder');

    return {
      scheme: toSchemeSummary(scheme),
      is_potentially_suitable: unmet.length === 0,
      matched_criteria: matched,
      unmet_criteria: unmet,
    };
  };

  const results = relevant.map(evaluate);
  const suitable = results.filter((r) => r.is_potentially_suitable);
  const other = results
    .filter((r) => !r.is_potentially_suitable)
    .sort((a, b) => a.unmet_criteria.length - b.unmet_criteria.length);

  return {
    lang: input.lang,
    age: input.age,
    total_evaluated: results.length,
    suitable_count: suitable.length,
    suitable_schemes: suitable,
    other_schemes: other,
    disclaimer:
      'Evaluated offline using cached sample rules. Reconnect to verify against the latest server rules.',
  };
}
