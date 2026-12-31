enum SchemeCategory {
  pension('Pension'),
  healthcare('Health-Care'),
  travel('Travel'),
  other('Other Benefits');

  const SchemeCategory(this.label);
  final String label;
}

class SchemeApplicationLink {
  const SchemeApplicationLink({
    required this.label,
    required this.url,
  });

  final String label;
  final String url;
}

class GovernmentScheme {
  const GovernmentScheme({
    required this.id,
    required this.title,
    required this.category,
    required this.provider,
    required this.summary,
    required this.benefits,
    required this.eligibilitySummary,
    required this.conditions,
    required this.requiredDocuments,
    required this.applicationLinks,
    required this.minAge,
    this.requiresLowIncome = false,
    this.requiresBankAccount = false,
    this.requiresLocalResidency = false,
    this.requiresPrescription = false,
    this.requiresUtilityHolder = false,
    this.requiresGovId = true,
  });

  final String id;
  final String title;
  final SchemeCategory category;
  final String provider; // Issuing department / ministry
  final String summary; // Scheme description
  final String benefits;
  final String eligibilitySummary;
  final List<String> conditions;
  final List<String> requiredDocuments;
  final List<SchemeApplicationLink> applicationLinks;
  final int minAge;
  final bool requiresLowIncome;
  final bool requiresBankAccount;
  final bool requiresLocalResidency;
  final bool requiresPrescription;
  final bool requiresUtilityHolder;
  final bool requiresGovId;
}
