enum MoodLevel {
  great('Great', 4),
  okay('Okay', 3),
  low('Low', 2),
  needHelp('Need Help', 1);

  const MoodLevel(this.label, this.score);
  final String label;
  final int score;
}

class DailyCheckIn {
  const DailyCheckIn({
    required this.id,
    required this.profileId,
    required this.dateKey,
    required this.moodLevel,
    this.systolicBp,
    this.diastolicBp,
    this.bloodSugar,
    this.weightKg,
    this.notes = '',
    required this.createdAt,
  });

  final String id;
  final String profileId;
  final String dateKey;
  final MoodLevel moodLevel;
  final int? systolicBp;
  final int? diastolicBp;
  final double? bloodSugar;
  final double? weightKg;
  final String notes;
  final DateTime createdAt;

  String? get bloodPressureText {
    if (systolicBp == null || diastolicBp == null) return null;
    return '$systolicBp/$diastolicBp mmHg';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'profileId': profileId,
        'dateKey': dateKey,
        'moodLevel': moodLevel.name,
        'systolicBp': systolicBp,
        'diastolicBp': diastolicBp,
        'bloodSugar': bloodSugar,
        'weightKg': weightKg,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory DailyCheckIn.fromJson(Map<String, dynamic> json) => DailyCheckIn(
        id: json['id'] as String,
        profileId: json['profileId'] as String? ?? 'default_senior',
        dateKey: json['dateKey'] as String? ?? '',
        moodLevel: MoodLevel.values.firstWhere(
          (v) => v.name == json['moodLevel'],
          orElse: () => MoodLevel.okay,
        ),
        systolicBp: (json['systolicBp'] as num?)?.toInt(),
        diastolicBp: (json['diastolicBp'] as num?)?.toInt(),
        bloodSugar: (json['bloodSugar'] as num?)?.toDouble(),
        weightKg: (json['weightKg'] as num?)?.toDouble(),
        notes: json['notes'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}
