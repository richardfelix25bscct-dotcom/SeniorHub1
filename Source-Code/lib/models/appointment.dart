enum AppointmentStatus {
  scheduled('Scheduled'),
  completed('Completed'),
  cancelled('Cancelled');

  const AppointmentStatus(this.label);
  final String label;
}

class Appointment {
  const Appointment({
    required this.id,
    required this.profileId,
    required this.title,
    required this.providerName,
    this.location = '',
    required this.scheduledAt,
    this.notes = '',
    this.status = AppointmentStatus.scheduled,
  });

  final String id;
  final String profileId;
  final String title;
  final String providerName;
  final String location;
  final DateTime scheduledAt;
  final String notes;
  final AppointmentStatus status;

  Appointment copyWith({
    String? title,
    String? providerName,
    String? location,
    DateTime? scheduledAt,
    String? notes,
    AppointmentStatus? status,
  }) {
    return Appointment(
      id: id,
      profileId: profileId,
      title: title ?? this.title,
      providerName: providerName ?? this.providerName,
      location: location ?? this.location,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      notes: notes ?? this.notes,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'profileId': profileId,
        'title': title,
        'providerName': providerName,
        'location': location,
        'scheduledAt': scheduledAt.toIso8601String(),
        'notes': notes,
        'status': status.name,
      };

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as String,
        profileId: json['profileId'] as String? ?? 'default_senior',
        title: json['title'] as String? ?? '',
        providerName: json['providerName'] as String? ?? '',
        location: json['location'] as String? ?? '',
        scheduledAt: DateTime.tryParse(json['scheduledAt'] as String? ?? '') ?? DateTime.now(),
        notes: json['notes'] as String? ?? '',
        status: AppointmentStatus.values.firstWhere(
          (v) => v.name == json['status'],
          orElse: () => AppointmentStatus.scheduled,
        ),
      );
}
