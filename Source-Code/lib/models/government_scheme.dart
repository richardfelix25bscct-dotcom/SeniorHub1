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

  Map<String, dynamic> toJson() => {
        'label': label,
        'url': url,
      };

  factory SchemeApplicationLink.fromJson(Map<String, dynamic> json) => SchemeApplicationLink(
        label: json['label'] as String? ?? '',
        url: json['url'] as String? ?? '',
      );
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category.name,
        'provider': provider,
        'summary': summary,
        'benefits': benefits,
        'eligibilitySummary': eligibilitySummary,
        'conditions': conditions,
        'requiredDocuments': requiredDocuments,
        'applicationLinks': applicationLinks.map((e) => e.toJson()).toList(),
        'minAge': minAge,
        'requiresLowIncome': requiresLowIncome,
        'requiresBankAccount': requiresBankAccount,
        'requiresLocalResidency': requiresLocalResidency,
        'requiresPrescription': requiresPrescription,
        'requiresUtilityHolder': requiresUtilityHolder,
        'requiresGovId': requiresGovId,
      };

  factory GovernmentScheme.fromJson(Map<String, dynamic> json) => GovernmentScheme(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        category: SchemeCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => SchemeCategory.other,
        ),
        provider: json['provider'] as String? ?? '',
        summary: json['summary'] as String? ?? '',
        benefits: json['benefits'] as String? ?? '',
        eligibilitySummary: json['eligibilitySummary'] as String? ?? '',
        conditions: (json['conditions'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        requiredDocuments: (json['requiredDocuments'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        applicationLinks: (json['applicationLinks'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SchemeApplicationLink.fromJson)
            .toList(),
        minAge: (json['minAge'] as num?)?.toInt() ?? 60,
        requiresLowIncome: json['requiresLowIncome'] as bool? ?? false,
        requiresBankAccount: json['requiresBankAccount'] as bool? ?? false,
        requiresLocalResidency: json['requiresLocalResidency'] as bool? ?? false,
        requiresPrescription: json['requiresPrescription'] as bool? ?? false,
        requiresUtilityHolder: json['requiresUtilityHolder'] as bool? ?? false,
        requiresGovId: json['requiresGovId'] as bool? ?? true,
      );
}
