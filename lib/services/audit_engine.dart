import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/audit_model.dart';
import '../models/user_model.dart';

const String genesisHash = '0000000000000000000000000000000000000000000000000000000000000000';

String computeLogHash(
  String prevHash,
  String timestamp,
  String actorId,
  String action,
  String entityId,
  String payloadSummary,
) {
  final content = '$prevHash|$timestamp|$actorId|$action|$entityId|$payloadSummary';
  final bytes = utf8.encode(content);
  return sha256.convert(bytes).toString();
}

class IntegrityCheckResult {
  final bool isValid;
  final int? brokenIndex;
  final String message;

  const IntegrityCheckResult({
    required this.isValid,
    this.brokenIndex,
    required this.message,
  });
}

class AuditLedger {
  final List<AuditLog> _logs = [];

  AuditLedger([List<AuditLog>? initialLogs]) {
    if (initialLogs != null && initialLogs.isNotEmpty) {
      _logs.addAll(initialLogs);
    } else {
      // Genesis log
      appendLog(
        actorId: 'system',
        actorName: 'System',
        actorRole: UserRole.admin,
        action: 'LEDGER_INITIALIZED',
        entityType: 'SYSTEM',
        entityId: '000',
        payloadSummary: 'Genesis audit log initialized with SHA-256 tamper-evident chain',
      );
    }
  }

  List<AuditLog> getLogs() => List.unmodifiable(_logs);

  AuditLog appendLog({
    required String actorId,
    required String actorName,
    required UserRole actorRole,
    required String action,
    required String entityType,
    required String entityId,
    required String payloadSummary,
  }) {
    final prevHash = _logs.isNotEmpty ? _logs.last.hash : genesisHash;
    final timestamp = DateTime.now().toUtc().toIso8601String();
    final hash = computeLogHash(prevHash, timestamp, actorId, action, entityId, payloadSummary);

    final logEntry = AuditLog(
      id: 'audit-${DateTime.now().millisecondsSinceEpoch}-${_logs.length}',
      actorId: actorId,
      actorName: actorName,
      actorRole: actorRole,
      action: action,
      entityType: entityType,
      entityId: entityId,
      payloadSummary: payloadSummary,
      timestamp: timestamp,
      prevHash: prevHash,
      hash: hash,
    );

    _logs.add(logEntry);
    return logEntry;
  }

  IntegrityCheckResult verifyIntegrity() {
    if (_logs.isEmpty) {
      return const IntegrityCheckResult(
        isValid: true,
        brokenIndex: null,
        message: 'Ledger is empty.',
      );
    }

    for (int i = 0; i < _logs.length; i++) {
      final current = _logs[i];
      final expectedPrevHash = i == 0 ? genesisHash : _logs[i - 1].hash;

      if (current.prevHash != expectedPrevHash) {
        return IntegrityCheckResult(
          isValid: false,
          brokenIndex: i,
          message: 'Broken chain link at block #$i: Previous hash mismatch.',
        );
      }

      final expectedHash = computeLogHash(
        current.prevHash,
        current.timestamp,
        current.actorId,
        current.action,
        current.entityId,
        current.payloadSummary,
      );

      if (current.hash != expectedHash) {
        return IntegrityCheckResult(
          isValid: false,
          brokenIndex: i,
          message: 'Cryptographic tampering detected at block #$i! Hash mismatch.',
        );
      }
    }

    return IntegrityCheckResult(
      isValid: true,
      brokenIndex: null,
      message: 'Cryptographic ledger verified 100% authentic across ${_logs.length} blocks.',
    );
  }

  void tamperLogForDemo(int index) {
    if (index >= 0 && index < _logs.length) {
      final target = _logs[index];
      _logs[index] = target.copyWith(
        payloadSummary: '${target.payloadSummary} [MODIFIED: UNAUTHORIZED GRADE OVERRIDE]',
      );
    }
  }
}
