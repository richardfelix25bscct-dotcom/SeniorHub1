enum DoseStatus {
  taken('Taken'),
  skipped('Skipped');

  const DoseStatus(this.label);
  final String label;
}

class DoseLog {
  const DoseLog({
    required this.id,
    required this.medicationId,
    required this.dateKey,
    required this.scheduledTime,
    required this.status,
    required this.loggedAt,
    this.note = '',
  });

  final String id;
  final String medicationId;
  final String dateKey; // YYYY-MM-DD
  final String scheduledTime; // HH:mm
  final DoseStatus status;
  final DateTime loggedAt;
  final String note;

  DoseLog copyWith({
    DoseStatus? status,
    DateTime? loggedAt,
    String? note,
  }) {
    return DoseLog(
      id: id,
      medicationId: medicationId,
      dateKey: dateKey,
      scheduledTime: scheduledTime,
      status: status ?? this.status,
      loggedAt: loggedAt ?? this.loggedAt,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicationId': medicationId,
        'dateKey': dateKey,
        'scheduledTime': scheduledTime,
        'status': status.name,
        'loggedAt': loggedAt.toIso8601String(),
        'note': note,
      };

  factory DoseLog.fromJson(Map<String, dynamic> json) => DoseLog(
        id: json['id'] as String,
        medicationId: json['medicationId'] as String,
        dateKey: json['dateKey'] as String,
        scheduledTime: json['scheduledTime'] as String,
        status: DoseStatus.values.firstWhere(
          (v) => v.name == json['status'],
          orElse: () => DoseStatus.taken,
        ),
        loggedAt: DateTime.tryParse(json['loggedAt'] as String? ?? '') ?? DateTime.now(),
        note: json['note'] as String? ?? '',
      );
}
