enum AuditLedgerStatus {
  healthy,
  tampered;

  String get displayName {
    switch (this) {
      case AuditLedgerStatus.healthy:
        return 'HEALTHY';
      case AuditLedgerStatus.tampered:
        return 'TAMPERED';
    }
  }

  static AuditLedgerStatus fromString(String val) {
    switch (val.toUpperCase()) {
      case 'HEALTHY':
        return AuditLedgerStatus.healthy;
      case 'TAMPERED':
        return AuditLedgerStatus.tampered;
      default:
        return AuditLedgerStatus.healthy;
    }
  }

  String toJson() => displayName;
}

class TelemetryMetrics {
  final int totalSubmissions;
  final int pendingQueueDepth;
  final int approvedCount;
  final int rejectedCount;
  final int needsInfoCount;
  final double avgTurnaroundHours;
  final int aiScoringLatencyMs;
  final double aiVerifierAgreementRate;
  final AuditLedgerStatus auditLedgerStatus;

  const TelemetryMetrics({
    required this.totalSubmissions,
    required this.pendingQueueDepth,
    required this.approvedCount,
    required this.rejectedCount,
    required this.needsInfoCount,
    required this.avgTurnaroundHours,
    required this.aiScoringLatencyMs,
    required this.aiVerifierAgreementRate,
    required this.auditLedgerStatus,
  });

  TelemetryMetrics copyWith({
    int? totalSubmissions,
    int? pendingQueueDepth,
    int? approvedCount,
    int? rejectedCount,
    int? needsInfoCount,
    double? avgTurnaroundHours,
    int? aiScoringLatencyMs,
    double? aiVerifierAgreementRate,
    AuditLedgerStatus? auditLedgerStatus,
  }) {
    return TelemetryMetrics(
      totalSubmissions: totalSubmissions ?? this.totalSubmissions,
      pendingQueueDepth: pendingQueueDepth ?? this.pendingQueueDepth,
      approvedCount: approvedCount ?? this.approvedCount,
      rejectedCount: rejectedCount ?? this.rejectedCount,
      needsInfoCount: needsInfoCount ?? this.needsInfoCount,
      avgTurnaroundHours: avgTurnaroundHours ?? this.avgTurnaroundHours,
      aiScoringLatencyMs: aiScoringLatencyMs ?? this.aiScoringLatencyMs,
      aiVerifierAgreementRate: aiVerifierAgreementRate ?? this.aiVerifierAgreementRate,
      auditLedgerStatus: auditLedgerStatus ?? this.auditLedgerStatus,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalSubmissions': totalSubmissions,
      'pendingQueueDepth': pendingQueueDepth,
      'approvedCount': approvedCount,
      'rejectedCount': rejectedCount,
      'needsInfoCount': needsInfoCount,
      'avgTurnaroundHours': avgTurnaroundHours,
      'aiScoringLatencyMs': aiScoringLatencyMs,
      'aiVerifierAgreementRate': aiVerifierAgreementRate,
      'auditLedgerStatus': auditLedgerStatus.toJson(),
    };
  }

  factory TelemetryMetrics.fromJson(Map<String, dynamic> json) {
    return TelemetryMetrics(
      totalSubmissions: (json['totalSubmissions'] as num?)?.toInt() ?? 0,
      pendingQueueDepth: (json['pendingQueueDepth'] as num?)?.toInt() ?? 0,
      approvedCount: (json['approvedCount'] as num?)?.toInt() ?? 0,
      rejectedCount: (json['rejectedCount'] as num?)?.toInt() ?? 0,
      needsInfoCount: (json['needsInfoCount'] as num?)?.toInt() ?? 0,
      avgTurnaroundHours: (json['avgTurnaroundHours'] as num?)?.toDouble() ?? 0.0,
      aiScoringLatencyMs: (json['aiScoringLatencyMs'] as num?)?.toInt() ?? 0,
      aiVerifierAgreementRate: (json['aiVerifierAgreementRate'] as num?)?.toDouble() ?? 0.0,
      auditLedgerStatus: AuditLedgerStatus.fromString(
        json['auditLedgerStatus'] as String? ?? 'HEALTHY',
      ),
    );
  }
}
