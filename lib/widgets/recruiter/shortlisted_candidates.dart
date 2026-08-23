import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';
import '../../models/evidence_model.dart';

class ShortlistedCandidates extends StatelessWidget {
  const ShortlistedCandidates({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final shortlisted = provider.shortlistedCandidateIds;

    final candidates = provider.users.where((u) => shortlisted.contains(u.id)).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Shortlisted Talent Cohort', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('${candidates.length} candidates shortlisted for technical assessment & interview',
                      style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.file_download),
                label: const Text('Export Verified Cohort CSV'),
                onPressed: () {
                  provider.showToast('Exporting shortlisted cohort records to CSV...', backgroundColor: const Color(0xFF10B981));
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (candidates.isEmpty)
            Container(
              padding: const EdgeInsets.all(40),
              alignment: Alignment.center,
              child: const Text('No candidates currently shortlisted. Browse candidate search to add talent.'),
            )
          else
            ...candidates.map((cand) {
              final verified = provider.evidences
                  .where((e) => e.userId == cand.id && e.status == EvidenceStatus.approved)
                  .toList();

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundImage: NetworkImage(cand.avatarUrl),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cand.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 2),
                          Text('${cand.institution ?? 'IIT Bombay'} • ${cand.degree ?? 'B.Tech CSE'} • CGPA: ${cand.cgpa ?? '9.42'}',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF818CF8))),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: verified.map((ev) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(ev.skillName,
                                    style: const TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.w700)),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        provider.showToast('Interview invitation email dispatched to ${cand.email}', backgroundColor: const Color(0xFF6366F1));
                      },
                      child: const Text('Schedule Interview'),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
                      onPressed: () => provider.toggleShortlistCandidate(cand.id),
                      tooltip: 'Remove from Shortlist',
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
