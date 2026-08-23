import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';
import '../common/status_badge.dart';

class VerifierDashboard extends StatelessWidget {
  const VerifierDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final telemetry = provider.telemetry;

    final pendingList = provider.evidences.where(
      (e) => e.status == EvidenceStatus.inReview || e.status == EvidenceStatus.submitted,
    ).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF047857), Color(0xFF0D9488)],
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
                        'Faculty Verifier Evaluation Center',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Review student artifact submissions against standardized rubric criteria with NLP AI advisory support',
                        style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 13),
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
                  child: const Icon(Icons.fact_check, size: 48, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Metrics
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _statCard('Pending Queue', '${pendingList.length}', 'Awaiting Review', Icons.hourglass_top,
                      const Color(0xFFF59E0B), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _statCard('Turnaround Time', '${telemetry.avgTurnaroundHours}h', 'Avg. Verification Speed', Icons.speed,
                      const Color(0xFF6366F1), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _statCard('AI Agreement Rate', '${telemetry.aiVerifierAgreementRate}%', 'Scoring Calibration', Icons.auto_awesome,
                      const Color(0xFF10B981), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _statCard('Verified Total', '${telemetry.approvedCount}', 'Recorded On Ledger', Icons.verified,
                      const Color(0xFF0EA5E9), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Pending Queue Table Card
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('High-Priority Verification Queue',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.rate_review),
                      label: const Text('Open Review Workspace'),
                      onPressed: () => provider.setActiveView('evidence-review'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (pendingList.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('All pending submissions have been verified! 🎉')),
                  )
                else
                  ...pendingList.map((ev) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundImage: NetworkImage(ev.studentAvatar),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ev.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                const SizedBox(height: 3),
                                Text(
                                  '${ev.studentName} (${ev.department}) • Skill: ${ev.skillName}',
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF818CF8)),
                                ),
                              ],
                            ),
                          ),
                          if (ev.aiScore != null)
                            Container(
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF8B5CF6).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'AI: ${(ev.aiScore!.confidenceScore * 100).round()}% (${ev.aiScore!.suggestedLevel.displayName})',
                                style: const TextStyle(color: Color(0xFFA78BFA), fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ),
                          StatusBadge(status: ev.status, isSmall: true),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            ),
                            onPressed: () {
                              provider.setSelectedReviewEvidence(ev.id);
                              provider.setActiveView('evidence-review');
                            },
                            child: const Text('Review', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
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
