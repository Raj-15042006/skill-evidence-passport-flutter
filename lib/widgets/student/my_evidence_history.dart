import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';
import '../common/status_badge.dart';

class MyEvidenceHistory extends StatefulWidget {
  const MyEvidenceHistory({super.key});

  @override
  State<MyEvidenceHistory> createState() => _MyEvidenceHistoryState();
}

class _MyEvidenceHistoryState extends State<MyEvidenceHistory> {
  String _statusFilter = 'All';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final user = provider.currentUser;
    final isDark = provider.isDarkMode;

    final myEvidences = provider.evidences.where((e) => e.userId == user.id).toList();

    final filtered = myEvidences.where((ev) {
      final matchesStatus = _statusFilter == 'All' || ev.status.name == _statusFilter.toLowerCase();
      final matchesSearch = _search.isEmpty ||
          ev.title.toLowerCase().contains(_search.toLowerCase()) ||
          ev.skillName.toLowerCase().contains(_search.toLowerCase());
      return matchesStatus && matchesSearch;
    }).toList();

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
                  const Text('My Skill Evidence History', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('Track verification audit statuses, AI pre-screen ratings, and faculty comments',
                      style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.cloud_upload),
                label: const Text('Submit New Evidence'),
                onPressed: () => provider.setActiveView('upload-evidence'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Filters & Search
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Search my submitted projects and artifacts...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              DropdownButton<String>(
                value: _statusFilter,
                dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                items: ['All', 'approved', 'inReview', 'submitted', 'rejected', 'needsInfo'].map((s) {
                  return DropdownMenuItem(value: s, child: Text('Status: $s'));
                }).toList(),
                onChanged: (v) => setState(() => _statusFilter = v ?? 'All'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(40),
              alignment: Alignment.center,
              child: const Text('No matching evidence submissions found.'),
            )
          else
            ...filtered.map((ev) => _evidenceHistoryCard(ev, provider, isDark)),
        ],
      ),
    );
  }

  Widget _evidenceHistoryCard(Evidence ev, PassportProvider provider, bool isDark) {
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.description, color: Color(0xFF818CF8)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ev.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${ev.skillName} • ${ev.type.displayName} • Submitted on ${ev.submittedAt.split('T').first}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF818CF8))),
                  ],
                ),
              ),
              StatusBadge(status: ev.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(ev.description,
              style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155), height: 1.4)),
          const SizedBox(height: 16),

          // AI and Verifier Results
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (ev.aiScore != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, size: 14, color: Color(0xFFA78BFA)),
                      const SizedBox(width: 6),
                      Text('AI Confidence: ${(ev.aiScore!.confidenceScore * 100).round()}% (${ev.aiScore!.suggestedLevel.displayName})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              if (ev.verification != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified, size: 14, color: Color(0xFF10B981)),
                      const SizedBox(width: 6),
                      Text('Faculty Score: ${ev.verification!.totalScore}/100 pts (${ev.verification!.verifierName})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF10B981))),
                    ],
                  ),
                ),
            ],
          ),

          if (ev.verification?.comments != null && ev.verification!.comments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.chat_bubble_outline, size: 16, color: Color(0xFF818CF8)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Faculty Reviewer Note: "${ev.verification!.comments}"',
                      style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
