class Mission {
  Mission({
    required this.id,
    required this.reference,
    required this.type,
    required this.priority,
    required this.status,
    required this.description,
    required this.slaLevel,
    required this.estimatedDurationMinutes,
    required this.totalWorkingTimeMinutes,
    required this.onSiteTimeMinutes,
    required this.travelTimeMinutes,
    required this.startedAt,
    required this.completedAt,
    required this.dueAt,
    required this.location,
  });

  final int id;
  final String? reference;
  final String? type;
  final String? priority;
  final String? status;
  final String? description;
  final String? slaLevel;
  final int? estimatedDurationMinutes;
  final int? totalWorkingTimeMinutes;
  final int? onSiteTimeMinutes;
  final int? travelTimeMinutes;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? dueAt;
  final MissionLocation location;

  factory Mission.fromJson(Map<String, dynamic> json) {
    return Mission(
      id: json['id'] as int,
      reference: json['reference'] as String?,
      type: json['type'] as String?,
      priority: json['priority'] as String?,
      status: json['status'] as String?,
      description: json['description'] as String?,
      slaLevel: json['sla_level'] as String?,
      estimatedDurationMinutes: json['estimated_duration_minutes'] as int?,
      totalWorkingTimeMinutes: json['total_working_time_minutes'] as int?,
      onSiteTimeMinutes: json['on_site_time_minutes'] as int?,
      travelTimeMinutes: json['travel_time_minutes'] as int?,
      startedAt: _dateOrNull(json['started_at']),
      completedAt: _dateOrNull(json['completed_at']),
      dueAt: _dateOrNull(json['due_at']),
      location: MissionLocation.fromJson((json['location'] ?? <String, dynamic>{}) as Map<String, dynamic>),
    );
  }

  static DateTime? _dateOrNull(dynamic value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value as String);
  }
}

class MissionLocation {
  MissionLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.gouvernorat,
    required this.delegation,
    required this.mapsUrl,
  });

  final double? latitude;
  final double? longitude;
  final String? address;
  final String? gouvernorat;
  final String? delegation;
  final String? mapsUrl;

  factory MissionLocation.fromJson(Map<String, dynamic> json) {
    return MissionLocation(
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      address: json['address'] as String?,
      gouvernorat: json['gouvernorat'] as String?,
      delegation: json['delegation'] as String?,
      mapsUrl: json['maps_url'] as String?,
    );
  }
}
