import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/audit_model.dart';
import '../../models/telemetry_model.dart';

class AuditLogViewer extends StatelessWidget {
  const AuditLogViewer({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final logs = provider.auditLogs;
    final isHealthy = provider.telemetry.auditLedgerStatus == AuditLedgerStatus.healthy;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMobile)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Cryptographic SHA-256 Audit Ledger',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 2),
                    Text('Sequential hash-chain logging every action',
                        style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.bug_report, size: 14, color: Color(0xFFEF4444)),
                            label: const Text('Tamper #1', style: TextStyle(fontSize: 11)),
                            onPressed: () => provider.tamperAuditLedgerForDemo(0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.verified_user, size: 14),
                            label: const Text('Verify Chain', style: TextStyle(fontSize: 11)),
                            onPressed: () => _verifyChain(context, provider),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Cryptographic SHA-256 Audit Ledger',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        Text('Immutable sequential hash-chain logging every authentication, submission, and verification decision',
                            style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                      ],
                    ),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.bug_report, color: Color(0xFFEF4444)),
                          label: const Text('Tamper Block #1 (Demo)'),
                          onPressed: () => provider.tamperAuditLedgerForDemo(0),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.verified_user),
                          label: const Text('Verify Chain Integrity'),
                          onPressed: () => _verifyChain(context, provider),
                        ),
                      ],
                    ),
                  ],
                ),
              const SizedBox(height: 20),

              // Ledger Integrity Status Strip
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isHealthy ? const Color(0xFF10B981).withValues(alpha: 0.12) : const Color(0xFFEF4444).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isHealthy ? const Color(0xFF10B981) : const Color(0xFFEF4444)),
                ),
                child: Row(
                  children: [
                    Icon(isHealthy ? Icons.shield : Icons.broken_image,
                        color: isHealthy ? const Color(0xFF10B981) : const Color(0xFFEF4444), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isHealthy
                            ? 'Ledger Status: 100% Cryptographically Valid across ${logs.length} blocks'
                            : 'WARNING: Block hash chain link broken! Immediate audit inspection required.',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: isHealthy ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Sequential Block Chain List
              ...logs.asMap().entries.map((entry) {
                final idx = entry.key;
                final log = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text('BLOCK #$idx',
                                    style: const TextStyle(
                                        color: Color(0xFF818CF8), fontWeight: FontWeight.w800, fontSize: 10)),
                              ),
                              const SizedBox(width: 8),
                              Text(log.action, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            ],
                          ),
                          Text(log.timestamp.split('T').first, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('Actor: ${log.actorName} (${log.actorRole.displayName}) • Entity: ${log.entityType}',
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFF818CF8))),
                      const SizedBox(height: 4),
                      Text('Payload: ${log.payloadSummary}',
                          style: TextStyle(fontSize: 11.5, color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155))),
                      const SizedBox(height: 10),

                      // Hashes
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PrevHash: ${log.prevHash}',
                                style: const TextStyle(fontSize: 9.5, fontFamily: 'monospace', color: Colors.grey),
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text('Current Hash: ${log.hash}',
                                style: const TextStyle(
                                    fontSize: 9.5,
                                    fontFamily: 'monospace',
                                    color: Color(0xFF10B981),
                                    fontWeight: FontWeight.w700),
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  static void _verifyChain(BuildContext context, PassportProvider provider) {
    final res = provider.verifyAuditLedgerIntegrity();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            Icon(res.isValid ? Icons.check_circle : Icons.error,
                color: res.isValid ? const Color(0xFF10B981) : const Color(0xFFEF4444)),
            const SizedBox(width: 10),
            Text(res.isValid ? 'Chain Integrity Verified' : 'Tampering Detected!'),
          ],
        ),
        content: Text(res.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
