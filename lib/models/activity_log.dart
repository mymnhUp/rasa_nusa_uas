
class ActivityLog {
  final String id;
  final String action;
  final String entityType;
  final String entityId;
  final String entityName;
  final String description;
  final DateTime createdAt;

  const ActivityLog({
    required this.id,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.entityName,
    required this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action,
      'entity_type': entityType,
      'entity_id': entityId,
      'entity_name': entityName,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      id: json['id']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      entityType: json['entity_type']?.toString() ?? '',
      entityId: json['entity_id']?.toString() ?? '',
      entityName: json['entity_name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      createdAt: DateTime.tryParse(
        json['created_at']?.toString() ?? '',
      ) ??
          DateTime.now(),
    );
  }
}