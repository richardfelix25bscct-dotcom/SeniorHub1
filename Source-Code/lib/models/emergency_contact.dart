class EmergencyContact {
  const EmergencyContact({
    required this.id,
    required this.profileId,
    required this.name,
    required this.relationship,
    required this.phoneNumber,
    this.isPrimary = false,
    this.sortOrder = 0,
  });

  final String id;
  final String profileId;
  final String name;
  final String relationship;
  final String phoneNumber;
  final bool isPrimary;
  final int sortOrder;

  EmergencyContact copyWith({
    String? name,
    String? relationship,
    String? phoneNumber,
    bool? isPrimary,
    int? sortOrder,
  }) {
    return EmergencyContact(
      id: id,
      profileId: profileId,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isPrimary: isPrimary ?? this.isPrimary,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'profileId': profileId,
        'name': name,
        'relationship': relationship,
        'phoneNumber': phoneNumber,
        'isPrimary': isPrimary,
        'sortOrder': sortOrder,
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) => EmergencyContact(
        id: json['id'] as String,
        profileId: json['profileId'] as String? ?? 'default_senior',
        name: json['name'] as String? ?? '',
        relationship: json['relationship'] as String? ?? '',
        phoneNumber: json['phoneNumber'] as String? ?? '',
        isPrimary: json['isPrimary'] as bool? ?? false,
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      );
}
