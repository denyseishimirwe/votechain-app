class AuditLogModel {
  final String logId;
  final String electionId;
  final String action;
  final String actorId;
  final DateTime timestamp;

  AuditLogModel({
    required this.logId,
    required this.electionId,
    required this.action,
    required this.actorId,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'electionId': electionId,
      'action': action,
      'actorId': actorId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory AuditLogModel.fromMap(String id, Map<String, dynamic> map) {
    return AuditLogModel(
      logId: id,
      electionId: map['electionId'] ?? '',
      action: map['action'] ?? '',
      actorId: map['actorId'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}
