import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';

class SkillGrowthTimeline extends StatelessWidget {
  const SkillGrowthTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final user = provider.currentUser;
    final isDark = provider.isDarkMode;

    final myEvidences = provider.evidences.where((e) => e.userId == user.id).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Skill Competency Growth Timeline',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('Chronological milestone progression of verified technical capabilities',
              style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
          const SizedBox(height: 32),

          if (myEvidences.isEmpty)
            const Center(child: Text('No milestones recorded yet.'))
          else
            ...myEvidences.asMap().entries.map((entry) {
              final idx = entry.key;
              final ev = entry.value;
              final isLast = idx == myEvidences.length - 1;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline column with icon and line
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ev.status == EvidenceStatus.approved
                              ? const Color(0xFF10B981)
                              : const Color(0xFF6366F1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          ev.status == EvidenceStatus.approved ? Icons.verified : Icons.hourglass_bottom,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 90,
                          color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                        ),
                    ],
                  ),
                  const SizedBox(width: 20),

                  // Content Card
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 24),
                      padding: const EdgeInsets.all(18),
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
                              Text(ev.skillName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                              Text(ev.submittedAt.split('T').first,
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF818CF8))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(ev.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Text(ev.description,
                              style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }
}
