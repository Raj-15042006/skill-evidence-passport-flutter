import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';
import '../../models/evidence_model.dart';
import '../common/status_badge.dart';

class CandidateProfileView extends StatelessWidget {
  final String candidateId;

  const CandidateProfileView({super.key, required this.candidateId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;

    final candidate = provider.users.firstWhere(
      (u) => u.id == candidateId,
      orElse: () => provider.users.first,
    );

    final verifiedEvidences = provider.evidences
        .where((e) => e.userId == candidate.id && e.status == EvidenceStatus.approved)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundImage: NetworkImage(candidate.avatarUrl),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(candidate.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text('${candidate.degree ?? 'B.Tech CSE'} • ${candidate.institution ?? 'IIT Bombay'}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('Roll No: ${candidate.rollNumber ?? '210050089'} • CGPA: ${candidate.cgpa ?? '9.42'}',
                          style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.bookmark_add),
                  label: const Text('Shortlist Candidate'),
                  onPressed: () => provider.toggleShortlistCandidate(candidate.id),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text('Verified Competency Artifacts & Rubric Breakdown',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),

          ...verifiedEvidences.map((ev) {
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
                      Text(ev.skillName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      StatusBadge(status: ev.status, isSmall: true),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(ev.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(ev.description,
                      style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Score: ${ev.verification?.totalScore ?? 95}/100 pts (${ev.verification?.proficiencyLevel.displayName ?? 'Expert'})',
                            style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w700, fontSize: 12)),
                        Text('Verified by: ${ev.verification?.verifierName ?? 'Faculty'}',
                            style: const TextStyle(fontSize: 11, color: Colors.grey)),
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
