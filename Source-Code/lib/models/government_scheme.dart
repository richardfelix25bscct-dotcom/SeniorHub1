enum SchemeCategory {
  pension('Pension'),
  healthcare('Health-Care'),
  travel('Travel'),
  other('Other Benefits');

  const SchemeCategory(this.label);
  final String label;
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
    required this.requiredDocuments,
    required this.minAge,
  });

  final String id;
  final String title;
  final SchemeCategory category;
  final String provider;
  final String summary;
  final String benefits;
  final String eligibilitySummary;
  final List<String> requiredDocuments;
  final int minAge;
}
