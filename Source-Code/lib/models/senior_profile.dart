import '../core/app_constants.dart';

class SeniorProfile {
  const SeniorProfile({
    required this.id,
    required this.fullName,
    required this.preferredName,
    this.dateOfBirth = '',
    this.bloodType = '',
    this.allergies = '',
    this.conditions = '',
    this.primaryPhysician = '',
    this.themeMode = 'system',
    this.languageCode = 'en',
    this.textScale = 1.0,
    this.highContrast = false,
    this.caregiverPinHash,
    required this.updatedAt,
  });

  final String id;
  final String fullName;
  final String preferredName;
  final String dateOfBirth;
  final String bloodType;
  final String allergies;
  final String conditions;
  final String primaryPhysician;
  final String themeMode;
  final String languageCode;
  final double textScale;
  final bool highContrast;
  final String? caregiverPinHash;
  final DateTime updatedAt;

  bool get hasCaregiverPin => caregiverPinHash != null && caregiverPinHash!.isNotEmpty;

  String get displayName {
    final preferred = preferredName.trim();
    if (preferred.isNotEmpty) return preferred;
    final full = fullName.trim();
    return full.isNotEmpty ? full : 'Friend';
  }

  SeniorProfile copyWith({
    String? fullName,
    String? preferredName,
    String? dateOfBirth,
    String? bloodType,
    String? allergies,
    String? conditions,
    String? primaryPhysician,
    String? themeMode,
    String? languageCode,
    double? textScale,
    bool? highContrast,
    String? caregiverPinHash,
    bool clearCaregiverPin = false,
    DateTime? updatedAt,
  }) {
    return SeniorProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      preferredName: preferredName ?? this.preferredName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      conditions: conditions ?? this.conditions,
      primaryPhysician: primaryPhysician ?? this.primaryPhysician,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      textScale: textScale ?? this.textScale,
      highContrast: highContrast ?? this.highContrast,
      caregiverPinHash: clearCaregiverPin ? null : (caregiverPinHash ?? this.caregiverPinHash),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'preferredName': preferredName,
        'dateOfBirth': dateOfBirth,
        'bloodType': bloodType,
        'allergies': allergies,
        'conditions': conditions,
        'primaryPhysician': primaryPhysician,
        'themeMode': themeMode,
        'languageCode': languageCode,
        'textScale': textScale,
        'highContrast': highContrast,
        'caregiverPinHash': caregiverPinHash,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SeniorProfile.fromJson(Map<String, dynamic> json) => SeniorProfile(
        id: json['id'] as String? ?? AppConstants.defaultProfileId,
        fullName: json['fullName'] as String? ?? '',
        preferredName: json['preferredName'] as String? ?? '',
        dateOfBirth: json['dateOfBirth'] as String? ?? '',
        bloodType: json['bloodType'] as String? ?? '',
        allergies: json['allergies'] as String? ?? '',
        conditions: json['conditions'] as String? ?? '',
        primaryPhysician: json['primaryPhysician'] as String? ?? '',
        themeMode: json['themeMode'] as String? ?? 'system',
        languageCode: json['languageCode'] as String? ?? 'en',
        textScale: (json['textScale'] as num?)?.toDouble() ?? 1.0,
        highContrast: json['highContrast'] as bool? ?? false,
        caregiverPinHash: json['caregiverPinHash'] as String?,
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      );

  static SeniorProfile initial() => SeniorProfile(
        id: AppConstants.defaultProfileId,
        fullName: 'Margaret Patel',
        preferredName: 'Margaret',
        dateOfBirth: '1951-04-12',
        bloodType: 'O+',
        allergies: 'Penicillin',
        conditions: 'Hypertension, Mild Osteoarthritis',
        primaryPhysician: 'Dr. Anita Sharma',
        themeMode: 'system',
        languageCode: 'en',
        textScale: 1.0,
        highContrast: false,
        updatedAt: DateTime.now(),
      );
}
