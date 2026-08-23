import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/telemetry_model.dart';

class AdminOverview extends StatelessWidget {
  const AdminOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final telemetry = provider.telemetry;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFB45309), Color(0xFFD97706)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'National Accreditation & Administrative Directorate',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'National skill taxonomy governance, cryptographic SHA-256 ledger integrity auditing, and system telemetry monitoring',
                        style: TextStyle(color: Color(0xFFFEF3C7), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.admin_panel_settings, size: 48, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Cryptographic Ledger Status Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: telemetry.auditLedgerStatus == AuditLedgerStatus.healthy
                  ? const Color(0xFF10B981).withValues(alpha: 0.12)
                  : const Color(0xFFEF4444).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: telemetry.auditLedgerStatus == AuditLedgerStatus.healthy
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  telemetry.auditLedgerStatus == AuditLedgerStatus.healthy ? Icons.security : Icons.warning_amber,
                  color: telemetry.auditLedgerStatus == AuditLedgerStatus.healthy
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        telemetry.auditLedgerStatus == AuditLedgerStatus.healthy
                            ? 'Cryptographic Audit Ledger: 100% HEALTHY & VERIFIED'
                            : 'TAMPERING DETECTED IN CRYPTOGRAPHIC AUDIT LEDGER!',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: telemetry.auditLedgerStatus == AuditLedgerStatus.healthy
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${provider.auditLogs.length} sequential blocks linked with SHA-256 hashes.',
                        style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.verified_user),
                  label: const Text('Verify Chain Integrity'),
                  onPressed: () {
                    final res = provider.verifyAuditLedgerIntegrity();
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Row(
                          children: [
                            Icon(res.isValid ? Icons.check_circle : Icons.error,
                                color: res.isValid ? const Color(0xFF10B981) : const Color(0xFFEF4444)),
                            const SizedBox(width: 10),
                            Text(res.isValid ? 'Chain Integrity Verified' : 'Tamper Detected'),
                          ],
                        ),
                        content: Text(res.message),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Stats
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _statCard('Total Registered Users', '${provider.users.length}', '4 Personas', Icons.people,
                      const Color(0xFF6366F1), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _statCard('Active Taxonomy Skills', '${provider.skills.length}', 'Standardized Catalog', Icons.account_tree,
                      const Color(0xFF10B981), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _statCard('Audit Blocks Logged', '${provider.auditLogs.length}', 'SHA-256 Ledger', Icons.receipt_long,
                      const Color(0xFFF59E0B), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _statCard('AI Scoring Latency', '${telemetry.aiScoringLatencyMs}ms', 'FastAPI & Rules', Icons.bolt,
                      const Color(0xFF0EA5E9), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Quick Management Actions
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Administrative Governance Tools',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _actionButton('Skill Taxonomy Manager', Icons.account_tree, const Color(0xFF6366F1), () {
                      provider.setActiveView('taxonomy-management');
                    }),
                    _actionButton('Job Role Benchmarks', Icons.work_history, const Color(0xFF10B981), () {
                      provider.setActiveView('job-role-management');
                    }),
                    _actionButton('User Directory & Roles', Icons.manage_accounts, const Color(0xFF0EA5E9), () {
                      provider.setActiveView('user-management');
                    }),
                    _actionButton('Cryptographic Audit Explorer', Icons.security, const Color(0xFFF59E0B), () {
                      provider.setActiveView('audit-log');
                    }),
                    _actionButton('System Telemetry Dashboard', Icons.speed, const Color(0xFF8B5CF6), () {
                      provider.setActiveView('telemetry');
                    }),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.15),
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.3)),
      ),
      onPressed: onTap,
    );
  }

  Widget _statCard(String title, String value, String subtitle, IconData icon, Color color, double width, bool isDark) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                Text(subtitle, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
