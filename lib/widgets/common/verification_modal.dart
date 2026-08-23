import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';

class VerificationModal extends StatefulWidget {
  final Evidence evidence;

  const VerificationModal({super.key, required this.evidence});

  @override
  State<VerificationModal> createState() => _VerificationModalState();
}

class _VerificationModalState extends State<VerificationModal> {
  String _decision = 'APPROVE';
  ProficiencyLevel _level = ProficiencyLevel.advanced;
  final Map<String, int> _scores = {};
  final TextEditingController _commentCtrl = TextEditingController();
  final TextEditingController _overrideReasonCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.evidence.aiScore != null) {
      _scores.addAll(widget.evidence.aiScore!.rubricSuggestions);
      _level = widget.evidence.aiScore!.suggestedLevel;
    }
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _overrideReasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final skill = provider.skills.firstWhere((s) => s.id == widget.evidence.skillId, orElse: () => provider.skills.first);
    final isDark = provider.isDarkMode;
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = min(screenWidth * 0.92, 600.0);

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: dialogWidth,
        maxHeight: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.rate_review, color: Color(0xFF6366F1), size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Evaluate: ${widget.evidence.title}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 20),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  // Student & Skill Header Info
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Candidate: ${widget.evidence.studentName} (${widget.evidence.department})',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        const SizedBox(height: 2),
                        Text('Skill Target: ${skill.name} • Version ${skill.taxonomyVersion}',
                            style: const TextStyle(color: Color(0xFF818CF8), fontSize: 11)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Decision Selector
                  const Text('Verification Verdict', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _verdictButton('APPROVE', 'Approve', Icons.check_circle, const Color(0xFF10B981)),
                      const SizedBox(width: 6),
                      _verdictButton('REQUEST_INFO', 'Request Info', Icons.help, const Color(0xFFF59E0B)),
                      const SizedBox(width: 6),
                      _verdictButton('REJECT', 'Reject', Icons.cancel, const Color(0xFFEF4444)),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Proficiency Level
                  const Text('Proficiency Rating', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: ProficiencyLevel.values.map((lvl) {
                      final isSel = _level == lvl;
                      return ChoiceChip(
                        label: Text(lvl.displayName),
                        selected: isSel,
                        onSelected: (val) => setState(() => _level = lvl),
                        selectedColor: const Color(0xFF6366F1),
                        labelStyle: TextStyle(
                          color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Rubric Criteria Sliders
                  const Text('Rubric Scoring Sliders', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  ...skill.rubricCriteria.map((crit) {
                    final currentVal = _scores[crit.id] ?? (crit.maxPoints * 0.8).round();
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
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                                    overflow: TextOverflow.ellipsis),
                              ),
                              Text('$currentVal / ${crit.maxPoints} pts',
                                  style: const TextStyle(
                                      color: Color(0xFF818CF8), fontWeight: FontWeight.w700, fontSize: 11)),
                            ],
                          ),
                          Slider(
                            value: currentVal.toDouble(),
                            min: 0,
                            max: crit.maxPoints.toDouble(),
                            divisions: crit.maxPoints,
                            activeColor: const Color(0xFF6366F1),
                            onChanged: (v) {
                              setState(() {
                                _scores[crit.id] = v.round();
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 8),

                  // Comments
                  TextField(
                    controller: _commentCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Faculty Verifier Feedback & Audit Notes',
                      hintText: 'Enter specific code quality notes and recommendations...',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    provider.decideVerification(
                      evidenceId: widget.evidence.id,
                      decision: _decision,
                      proficiencyLevel: _level,
                      rubricScores: _scores,
                      comments: _commentCtrl.text.isNotEmpty
                          ? _commentCtrl.text
                          : 'Verified and approved by faculty rubric assessment.',
                    );
                    Navigator.of(context).pop();
                  },
                  child: const Text('Confirm & Record Verdict'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _verdictButton(String id, String label, IconData icon, Color color) {
    final bool isSel = _decision == id;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _decision = id),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSel ? color.withValues(alpha: 0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSel ? color : Colors.grey.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: isSel ? color : Colors.grey),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                  color: isSel ? color : Colors.grey,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
