import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';
import '../common/status_badge.dart';

class VerificationQueue extends StatefulWidget {
  const VerificationQueue({super.key});

  @override
  State<VerificationQueue> createState() => _VerificationQueueState();
}

class _VerificationQueueState extends State<VerificationQueue> {
  String _search = '';
  String _selectedSkill = 'All';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;

    final pendingList = provider.evidences.where(
      (e) => e.status == EvidenceStatus.inReview || e.status == EvidenceStatus.submitted,
    ).toList();

    final filtered = pendingList.where((ev) {
      final matchesSkill = _selectedSkill == 'All' || ev.skillName == _selectedSkill;
      final matchesSearch = _search.isEmpty ||
          ev.title.toLowerCase().contains(_search.toLowerCase()) ||
          ev.studentName.toLowerCase().contains(_search.toLowerCase());
      return matchesSkill && matchesSearch;
    }).toList();

    final skillsList = ['All', ...provider.skills.map((s) => s.name).toSet()];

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
                  const Text('Pending Evidence Verification Queue',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('${pendingList.length} items awaiting faculty rubric scoring & ledger verification',
                      style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.rate_review),
                label: const Text('Launch Review Workspace'),
                onPressed: () => provider.setActiveView('evidence-review'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Filter bar
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Search by student name or artifact title...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _selectedSkill,
                dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                items: skillsList.map((s) => DropdownMenuItem(value: s, child: Text('Skill: $s'))).toList(),
                onChanged: (v) => setState(() => _selectedSkill = v ?? 'All'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text('No pending items matching filter criteria.')),
            )
          else
            ...filtered.map((ev) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(ev.studentAvatar),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ev.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text('${ev.studentName} (${ev.department}) • ${ev.skillName} • ${ev.type.displayName}',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF818CF8))),
                          const SizedBox(height: 6),
                          Text(ev.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StatusBadge(status: ev.status, isSmall: true),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.gavel, size: 14),
                          label: const Text('Evaluate', style: TextStyle(fontSize: 12)),
                          onPressed: () {
                            provider.setSelectedReviewEvidence(ev.id);
                            provider.setActiveView('evidence-review');
                          },
                        ),
                      ],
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
