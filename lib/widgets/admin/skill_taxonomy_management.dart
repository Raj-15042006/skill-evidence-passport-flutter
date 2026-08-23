import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/skill_model.dart';

class SkillTaxonomyManagement extends StatefulWidget {
  const SkillTaxonomyManagement({super.key});

  @override
  State<SkillTaxonomyManagement> createState() => _SkillTaxonomyManagementState();
}

class _SkillTaxonomyManagementState extends State<SkillTaxonomyManagement> {
  final _nameCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController(text: 'Artificial Intelligence');
  final _descCtrl = TextEditingController();
  final _keywordsCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    _descCtrl.dispose();
    _keywordsCtrl.dispose();
    super.dispose();
  }

  void _showAddSkillDialog(BuildContext context, PassportProvider provider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add New Standardized Skill to Taxonomy'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Skill Name', hintText: 'e.g. Distributed Consensus & Raft'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _categoryCtrl,
                decoration: const InputDecoration(labelText: 'Category', hintText: 'e.g. Distributed Systems'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Competency Description'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _keywordsCtrl,
                decoration: const InputDecoration(labelText: 'Keywords (comma-separated)', hintText: 'raft, paxos, consensus'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_nameCtrl.text.isEmpty) return;
              final keywords = _keywordsCtrl.text
                  .split(',')
                  .map((k) => k.trim())
                  .where((k) => k.isNotEmpty)
                  .toList();

              final newSkill = Skill(
                id: 'sk-${DateTime.now().millisecondsSinceEpoch}',
                name: _nameCtrl.text,
                category: _categoryCtrl.text,
                taxonomyVersion: 1,
                description: _descCtrl.text,
                icon: 'code',
                keywords: keywords,
                rubricCriteria: [
                  const RubricCriterion(id: 'rc-gen-1', name: 'Architecture & Correctness', maxPoints: 25, description: 'Core conceptual design'),
                  const RubricCriterion(id: 'rc-gen-2', name: 'Code Quality & Tests', maxPoints: 25, description: 'Modularity and test coverage'),
                  const RubricCriterion(id: 'rc-gen-3', name: 'Performance & Optimization', maxPoints: 25, description: 'Throughput and latency benchmarks'),
                  const RubricCriterion(id: 'rc-gen-4', name: 'Documentation & Demo', maxPoints: 25, description: 'Clear README and reproduction steps'),
                ],
              );
              provider.addSkillToTaxonomy(newSkill);
              Navigator.of(context).pop();
            },
            child: const Text('Add Skill'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;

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
                  const Text('National Skill Taxonomy Management', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('Govern national competency definitions, rubric frameworks, and taxonomy versions',
                      style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_circle),
                label: const Text('Add New Skill to Taxonomy'),
                onPressed: () => _showAddSkillDialog(context, provider),
              ),
            ],
          ),
          const SizedBox(height: 24),

          ...provider.skills.map((skill) {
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
                      Text(skill.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${skill.category} • v${skill.taxonomyVersion}',
                            style: const TextStyle(color: Color(0xFF818CF8), fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(skill.description,
                      style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                  const SizedBox(height: 12),
                  if (skill.keywords != null) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: skill.keywords!.map((k) {
                        return Chip(label: Text(k, style: const TextStyle(fontSize: 10)));
                      }).toList(),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
