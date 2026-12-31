class Medication {
  const Medication({
    required this.id,
    required this.profileId,
    required this.name,
    required this.dosage,
    this.instructions = '',
    this.frequency = 'Daily',
    required this.scheduledTimes,
    this.remainingQuantity = 30,
    this.isActive = true,
    required this.createdAt,
  });

  final String id;
  final String profileId;
  final String name;
  final String dosage;
  final String instructions;
  final String frequency;
  final List<String> scheduledTimes; // 24h HH:mm strings
  final int remainingQuantity;
  final bool isActive;
  final DateTime createdAt;

  bool get isLowStock => remainingQuantity <= 7;

  Medication copyWith({
    String? name,
    String? dosage,
    String? instructions,
    String? frequency,
    List<String>? scheduledTimes,
    int? remainingQuantity,
    bool? isActive,
  }) {
    return Medication(
      id: id,
      profileId: profileId,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      instructions: instructions ?? this.instructions,
      frequency: frequency ?? this.frequency,
      scheduledTimes: scheduledTimes ?? this.scheduledTimes,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'profileId': profileId,
        'name': name,
        'dosage': dosage,
        'instructions': instructions,
        'frequency': frequency,
        'scheduledTimes': scheduledTimes,
        'remainingQuantity': remainingQuantity,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Medication.fromJson(Map<String, dynamic> json) => Medication(
        id: json['id'] as String,
        profileId: json['profileId'] as String? ?? 'default_senior',
        name: json['name'] as String? ?? '',
        dosage: json['dosage'] as String? ?? '',
        instructions: json['instructions'] as String? ?? '',
        frequency: json['frequency'] as String? ?? 'Daily',
        scheduledTimes: (json['scheduledTimes'] as List<dynamic>? ?? ['08:00'])
            .map((e) => e.toString())
            .toList(),
        remainingQuantity: (json['remainingQuantity'] as num?)?.toInt() ?? 0,
        isActive: json['isActive'] as bool? ?? true,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}
