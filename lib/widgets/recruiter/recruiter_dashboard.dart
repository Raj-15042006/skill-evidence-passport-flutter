import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';
import '../../models/evidence_model.dart';

class RecruiterDashboard extends StatelessWidget {
  const RecruiterDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final students = provider.users.where((u) => u.role == UserRole.student).toList();
    final shortlisted = provider.shortlistedCandidateIds;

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
                colors: [Color(0xFF0284C7), Color(0xFF2563EB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Talent Discovery & Verification Hub',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Discover top-tier engineering talent with cryptographically verified skills, live project artifacts, and benchmark match rankings',
                        style: TextStyle(color: Color(0xFFE0F2FE), fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.person_search),
                        label: const Text('Search Verified Candidates'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0284C7),
                        ),
                        onPressed: () => provider.setActiveView('candidate-search'),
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
                  child: const Icon(Icons.business_center, size: 48, color: Colors.white),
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
                  _statCard('Verified Candidates', '${students.length}', 'Active Profiles', Icons.people,
                      const Color(0xFF0EA5E9), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _statCard('Shortlisted Talent', '${shortlisted.length}', 'Ready for Interview', Icons.bookmark_added,
                      const Color(0xFF6366F1), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _statCard('Job Benchmark Roles', '${provider.jobRoles.length}', 'Industry Calibrated', Icons.work,
                      const Color(0xFF10B981), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                  _statCard('Verified Credentials', '${provider.telemetry.approvedCount}', 'Immutable Artifacts', Icons.verified,
                      const Color(0xFFF59E0B), isWide ? (constraints.maxWidth - 48) / 4 : (constraints.maxWidth - 16) / 2, isDark),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Top Verified Candidates List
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
                    const Text('Top Ranked Candidates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.compare_arrows),
                      label: const Text('Compare Against Benchmark'),
                      onPressed: () => provider.setActiveView('candidate-comparison'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                ...students.map((student) {
                  final verifiedCount = provider.evidences
                      .where((e) => e.userId == student.id && e.status == EvidenceStatus.approved)
                      .length;
                  final isShortlisted = shortlisted.contains(student.id);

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
                          radius: 24,
                          backgroundImage: NetworkImage(student.avatarUrl),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(student.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                              const SizedBox(height: 2),
                              Text(
                                '${student.institution ?? 'IIT Bombay'} • ${student.degree ?? 'B.Tech CSE'} • CGPA: ${student.cgpa ?? '9.42'}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF818CF8)),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('$verifiedCount Verified Skills',
                              style: const TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 12),
                        IconButton(
                          icon: Icon(
                            isShortlisted ? Icons.bookmark : Icons.bookmark_border,
                            color: isShortlisted ? const Color(0xFF6366F1) : Colors.grey,
                          ),
                          onPressed: () => provider.toggleShortlistCandidate(student.id),
                          tooltip: 'Shortlist Candidate',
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
