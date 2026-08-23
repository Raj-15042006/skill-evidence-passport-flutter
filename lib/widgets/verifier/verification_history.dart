import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';
import '../common/status_badge.dart';

class VerificationHistory extends StatelessWidget {
  const VerificationHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final decidedList = provider.evidences.where((e) => e.verification != null).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Verification Decision Audit History',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('Full log of all faculty approvals, scorecards, and rubric ratings committed to ledger',
              style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
          const SizedBox(height: 24),

          if (decidedList.isEmpty)
            const Center(child: Text('No historical verification decisions recorded yet.'))
          else
            ...decidedList.map((ev) {
              final v = ev.verification!;
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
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
                        Text(ev.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        StatusBadge(status: ev.status, isSmall: true),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Candidate: ${ev.studentName} (${ev.department}) • Skill: ${ev.skillName}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF818CF8))),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Verified by: ${v.verifierName} (${v.proficiencyLevel.displayName})',
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                              Text('Total: ${v.totalScore}/100 pts',
                                  style: const TextStyle(
                                      color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('Verdict Note: "${v.comments}"',
                              style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                          const SizedBox(height: 4),
                          Text('Timestamp: ${v.decidedAt}',
                              style: const TextStyle(fontSize: 10, color: Colors.grey)),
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
  }
}
