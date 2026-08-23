import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';

class EvidenceReviewWorkspace extends StatefulWidget {
  const EvidenceReviewWorkspace({super.key});

  @override
  State<EvidenceReviewWorkspace> createState() => _EvidenceReviewWorkspaceState();
}

class _EvidenceReviewWorkspaceState extends State<EvidenceReviewWorkspace> {
  String _decision = 'APPROVE';
  ProficiencyLevel _level = ProficiencyLevel.advanced;
  final Map<String, int> _rubricScores = {};
  final _commentCtrl = TextEditingController();
  final _overrideReasonCtrl = TextEditingController();
  bool _isOverride = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    _overrideReasonCtrl.dispose();
    super.dispose();
  }

  void _syncScoresWithEvidence(Evidence ev) {
    if (ev.aiScore != null && _rubricScores.isEmpty) {
      _rubricScores.addAll(ev.aiScore!.rubricSuggestions);
      _level = ev.aiScore!.suggestedLevel;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;

    final pendingList = provider.evidences.where(
      (e) => e.status == EvidenceStatus.inReview || e.status == EvidenceStatus.submitted,
    ).toList();

    Evidence? activeEvidence;
    if (provider.selectedReviewEvidenceId != null) {
      activeEvidence = provider.evidences.firstWhere(
        (e) => e.id == provider.selectedReviewEvidenceId,
        orElse: () => pendingList.isNotEmpty ? pendingList.first : provider.evidences.first,
      );
    } else if (pendingList.isNotEmpty) {
      activeEvidence = pendingList.first;
    } else if (provider.evidences.isNotEmpty) {
      activeEvidence = provider.evidences.first;
    }

    if (activeEvidence != null) {
      _syncScoresWithEvidence(activeEvidence);
    }

    final skill = activeEvidence != null
        ? provider.skills.firstWhere((s) => s.id == activeEvidence!.skillId, orElse: () => provider.skills.first)
        : provider.skills.first;

    if (activeEvidence == null) {
      return const Center(child: Text('No evidence available for review.'));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 950;
        final isMobile = constraints.maxWidth < 600;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Evidence Review Workspace',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 2),
                        Text('Evaluating: ${activeEvidence!.title}',
                            style: TextStyle(
                                fontSize: 12,
                                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: const Text('Queue'),
                    onPressed: () => provider.setActiveView('verification-queue'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Responsive Pane Layout (Stacked on Mobile/Tablet Portrait, Side-by-Side on Desktop)
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _buildLeftArtifactPane(activeEvidence, isDark, isMobile)),
                    const SizedBox(width: 20),
                    Expanded(flex: 6, child: _buildRightRubricPane(activeEvidence, skill, provider, isDark, isMobile)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildLeftArtifactPane(activeEvidence, isDark, isMobile),
                    const SizedBox(height: 20),
                    _buildRightRubricPane(activeEvidence, skill, provider, isDark, isMobile),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLeftArtifactPane(Evidence activeEvidence, bool isDark, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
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
                radius: 22,
                backgroundImage: NetworkImage(activeEvidence.studentAvatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(activeEvidence.studentName,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    Text('${activeEvidence.department} • ${activeEvidence.studentEmail}',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF818CF8)),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),

          const Text('Artifact Description & Context',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 6),
          Text(activeEvidence.description,
              style: TextStyle(
                  fontSize: 12.5,
                  color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                  height: 1.4)),
          const SizedBox(height: 14),

          // External Link & Hash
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
                  children: [
                    const Icon(Icons.link, size: 16, color: Color(0xFF818CF8)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(activeEvidence.fileRef,
                          style: const TextStyle(fontSize: 11, color: Color(0xFF818CF8)),
                          overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('SHA-256: ${activeEvidence.contentHash}',
                    style: const TextStyle(fontSize: 9.5, fontFamily: 'monospace'),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // AI Advisory Card
          if (activeEvidence.aiScore != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: Color(0xFF818CF8), size: 16),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text('AI Advisory Evaluation Insights',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      ),
                      Text(
                        '${(activeEvidence.aiScore!.confidenceScore * 100).round()}% Match',
                        style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(activeEvidence.aiScore!.summary, style: const TextStyle(fontSize: 11.5, height: 1.4)),
                  const SizedBox(height: 6),
                  Text(
                    'AI Recommended Level: ${activeEvidence.aiScore!.suggestedLevel.displayName}',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF818CF8)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRightRubricPane(
      Evidence activeEvidence, Skill skill, PassportProvider provider, bool isDark, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Rubric Assessment: ${skill.name}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          Text('Taxonomy Version ${skill.taxonomyVersion}',
              style: const TextStyle(fontSize: 11, color: Color(0xFF818CF8))),
          const Divider(height: 20),

          // Sliders
          ...skill.rubricCriteria.map((crit) {
            final curVal = _rubricScores[crit.id] ?? (crit.maxPoints * 0.85).round();
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(crit.name,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                            overflow: TextOverflow.ellipsis),
                      ),
                      Text('$curVal / ${crit.maxPoints} pts',
                          style: const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.w800, fontSize: 12)),
                    ],
                  ),
                  Slider(
                    value: curVal.toDouble(),
                    min: 0,
                    max: crit.maxPoints.toDouble(),
                    divisions: crit.maxPoints,
                    activeColor: const Color(0xFF6366F1),
                    onChanged: (v) {
                      setState(() {
                        _rubricScores[crit.id] = v.round();
                      });
                    },
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),

          // Chips
          const Text('Assessed Proficiency Level', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: ProficiencyLevel.values.map((lvl) {
              final isSel = _level == lvl;
              return ChoiceChip(
                label: Text(lvl.displayName),
                selected: isSel,
                onSelected: (val) {
                  setState(() {
                    _level = lvl;
                    if (activeEvidence.aiScore != null && lvl != activeEvidence.aiScore!.suggestedLevel) {
                      _isOverride = true;
                    }
                  });
                },
                selectedColor: const Color(0xFF6366F1),
                labelStyle: TextStyle(
                  color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          if (_isOverride) ...[
            TextField(
              controller: _overrideReasonCtrl,
              decoration: const InputDecoration(
                labelText: 'AI Override Justification (Logged to Ledger)',
                hintText: 'Explain why differing from AI rating...',
              ),
            ),
            const SizedBox(height: 12),
          ],

          TextField(
            controller: _commentCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Faculty Feedback Note',
              hintText: 'Detailed verification remarks and rubric notes...',
            ),
          ),
          const SizedBox(height: 20),

          // Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.verified, size: 16),
                  label: const Text('Approve & Verify'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
                  onPressed: () {
                    provider.decideVerification(
                      evidenceId: activeEvidence.id,
                      decision: 'APPROVE',
                      proficiencyLevel: _level,
                      rubricScores: _rubricScores,
                      comments: _commentCtrl.text.isNotEmpty
                          ? _commentCtrl.text
                          : 'Verified and approved with rubric assessment.',
                      overrideReason: _isOverride ? _overrideReasonCtrl.text : null,
                    );
                    provider.setActiveView('verification-queue');
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.help_outline, size: 16),
                  label: const Text('Request Info'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B)),
                  onPressed: () {
                    provider.decideVerification(
                      evidenceId: activeEvidence.id,
                      decision: 'REQUEST_INFO',
                      proficiencyLevel: _level,
                      rubricScores: _rubricScores,
                      comments: _commentCtrl.text.isNotEmpty
                          ? _commentCtrl.text
                          : 'Please provide demo video and test suite execution logs.',
                    );
                    provider.setActiveView('verification-queue');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
