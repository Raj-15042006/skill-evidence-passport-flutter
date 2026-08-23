import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';
import '../../models/evidence_model.dart';

class CandidateSearch extends StatefulWidget {
  const CandidateSearch({super.key});

  @override
  State<CandidateSearch> createState() => _CandidateSearchState();
}

class _CandidateSearchState extends State<CandidateSearch> {
  String _searchQuery = '';
  final Set<String> _selectedSkills = {};
  double _minCgpa = 8.0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final students = provider.users.where((u) => u.role == UserRole.student).toList();

    final filteredStudents = students.where((s) {
      final matchesSearch = _searchQuery.isEmpty ||
          s.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (s.institution?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false) ||
          (s.department?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      final matchesCgpa = (s.cgpa ?? 9.0) >= _minCgpa;

      bool matchesSkills = true;
      if (_selectedSkills.isNotEmpty) {
        final verifiedSkills = provider.evidences
            .where((e) => e.userId == s.id && e.status == EvidenceStatus.approved)
            .map((e) => e.skillId)
            .toSet();
        matchesSkills = _selectedSkills.every((sk) => verifiedSkills.contains(sk));
      }

      return matchesSearch && matchesCgpa && matchesSkills;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Verified Candidate Search & Filtering',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('Search engineering talent with verifiable competency credentials across 800+ skills',
              style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
          const SizedBox(height: 20),

          // Search & Filters Card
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
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    hintText: 'Search by student name, college institution, or major...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 16),

                // Skill Chips Filter
                const Text('Require Specific Verified Skills:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: provider.skills.map((skill) {
                    final isSel = _selectedSkills.contains(skill.id);
                    return FilterChip(
                      label: Text(skill.name),
                      selected: isSel,
                      selectedColor: const Color(0xFF6366F1),
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _selectedSkills.add(skill.id);
                          } else {
                            _selectedSkills.remove(skill.id);
                          }
                        });
                      },
                      labelStyle: TextStyle(
                        color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // Minimum CGPA Slider
                Row(
                  children: [
                    Text('Minimum Academic CGPA: ${_minCgpa.toStringAsFixed(1)} / 10.0',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    const Spacer(),
                    SizedBox(
                      width: 200,
                      child: Slider(
                        value: _minCgpa,
                        min: 6.0,
                        max: 10.0,
                        divisions: 40,
                        activeColor: const Color(0xFF0EA5E9),
                        onChanged: (v) => setState(() => _minCgpa = v),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Results Grid
          if (filteredStudents.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text('No candidates matching your filter criteria.')),
            )
          else
            ...filteredStudents.map((student) {
              final studentEvidences = provider.evidences
                  .where((e) => e.userId == student.id && e.status == EvidenceStatus.approved)
                  .toList();
              final isShortlisted = provider.shortlistedCandidateIds.contains(student.id);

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
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundImage: NetworkImage(student.avatarUrl),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(student.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text(
                                '${student.institution ?? 'IIT Bombay'} • ${student.degree ?? 'B.Tech CSE'} • CGPA: ${student.cgpa ?? '9.42'}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF818CF8)),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            isShortlisted ? Icons.bookmark : Icons.bookmark_border,
                            color: isShortlisted ? const Color(0xFF6366F1) : Colors.grey,
                          ),
                          onPressed: () => provider.toggleShortlistCandidate(student.id),
                          tooltip: 'Toggle Shortlist',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Verified Skills Badges
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: studentEvidences.map((ev) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.verified, size: 12, color: Color(0xFF10B981)),
                              const SizedBox(width: 4),
                              Text(
                                '${ev.skillName} (${ev.verification?.totalScore ?? 95} pts)',
                                style: const TextStyle(
                                    color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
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
