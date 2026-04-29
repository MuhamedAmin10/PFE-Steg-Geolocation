class MobileNotification {
  MobileNotification({
    required this.type,
    required this.assignedAt,
    required this.missionId,
    required this.title,
    required this.message,
    required this.reference,
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  final String? type;
  final DateTime? assignedAt;
  final int? missionId;
  final String? title;
  final String? message;
  final String? reference;
  final double? latitude;
  final double? longitude;
  final String? address;

  factory MobileNotification.fromJson(Map<String, dynamic> json) {
    final location = (json['location'] ?? <String, dynamic>{}) as Map<String, dynamic>;

    return MobileNotification(
      type: json['type'] as String?,
      assignedAt: _dateOrNull(json['assigned_at']),
      missionId: json['mission_id'] as int?,
      title: json['title'] as String?,
      message: json['message'] as String?,
      reference: json['reference'] as String?,
      latitude: (location['latitude'] as num?)?.toDouble(),
      longitude: (location['longitude'] as num?)?.toDouble(),
      address: location['address'] as String?,
    );
  }

  static DateTime? _dateOrNull(dynamic value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value as String);
  }
}
