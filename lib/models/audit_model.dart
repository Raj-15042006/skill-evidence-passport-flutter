import 'user_model.dart';

class AuditLog {
  final String id;
  final String actorId;
  final String actorName;
  final UserRole actorRole;
  final String action;
  final String entityType;
  final String entityId;
  final String payloadSummary;
  final String timestamp;
  final String prevHash;
  final String hash;

  const AuditLog({
    required this.id,
    required this.actorId,
    required this.actorName,
    required this.actorRole,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.payloadSummary,
    required this.timestamp,
    required this.prevHash,
    required this.hash,
  });

  AuditLog copyWith({
    String? id,
    String? actorId,
    String? actorName,
    UserRole? actorRole,
    String? action,
    String? entityType,
    String? entityId,
    String? payloadSummary,
    String? timestamp,
    String? prevHash,
    String? hash,
  }) {
    return AuditLog(
      id: id ?? this.id,
      actorId: actorId ?? this.actorId,
      actorName: actorName ?? this.actorName,
      actorRole: actorRole ?? this.actorRole,
      action: action ?? this.action,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      payloadSummary: payloadSummary ?? this.payloadSummary,
      timestamp: timestamp ?? this.timestamp,
      prevHash: prevHash ?? this.prevHash,
      hash: hash ?? this.hash,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'actorId': actorId,
      'actorName': actorName,
      'actorRole': actorRole.toJson(),
      'action': action,
      'entityType': entityType,
      'entityId': entityId,
      'payloadSummary': payloadSummary,
      'timestamp': timestamp,
      'prevHash': prevHash,
      'hash': hash,
    };
  }

  factory AuditLog.fromJson(Map<String, dynamic> json) {
    return AuditLog(
      id: json['id'] as String,
      actorId: json['actorId'] as String,
      actorName: json['actorName'] as String,
      actorRole: UserRole.fromString(json['actorRole'] as String),
      action: json['action'] as String,
      entityType: json['entityType'] as String,
      entityId: json['entityId'] as String,
      payloadSummary: json['payloadSummary'] as String,
      timestamp: json['timestamp'] as String,
      prevHash: json['prevHash'] as String,
      hash: json['hash'] as String,
    );
  }
}
