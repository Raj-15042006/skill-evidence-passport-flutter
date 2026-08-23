import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';
import '../../models/job_role_model.dart';
import '../../models/evidence_model.dart';
import '../common/dual_radar_overlay.dart';

class CandidateComparisonView extends StatefulWidget {
  const CandidateComparisonView({super.key});

  @override
  State<CandidateComparisonView> createState() => _CandidateComparisonViewState();
}

class _CandidateComparisonViewState extends State<CandidateComparisonView> {
  String? _selectedCandidateId;
  String? _selectedJobRoleId;

  @override
  void initState() {
    super.initState();
    final provider = context.read<PassportProvider>();
    final students = provider.users.where((u) => u.role == UserRole.student).toList();
    if (students.isNotEmpty) {
      _selectedCandidateId = students.first.id;
    }
    if (provider.jobRoles.isNotEmpty) {
      _selectedJobRoleId = provider.jobRoles.first.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final students = provider.users.where((u) => u.role == UserRole.student).toList();

    final candidate = students.firstWhere(
      (s) => s.id == _selectedCandidateId,
      orElse: () => students.first,
    );

    final jobRole = provider.jobRoles.firstWhere(
      (j) => j.id == _selectedJobRoleId,
      orElse: () => provider.jobRoles.first,
    );

    final studentEvidences = provider.evidences
        .where((e) => e.userId == candidate.id && e.status == EvidenceStatus.approved)
        .toList();

    // Prepare dual radar data points
    final List<DualRadarDataPoint> comparisonData = jobRole.requiredSkills.map((req) {
      final match = studentEvidences.firstWhere(
        (e) => e.skillId == req.skillId,
        orElse: () => Evidence(
          id: '',
          userId: '',
          studentName: '',
          studentAvatar: '',
          studentEmail: '',
          department: '',
          skillId: '',
          skillName: '',
          skillCategory: '',
          type: EvidenceType.repository,
          title: '',
          description: '',
          fileRef: '',
          status: EvidenceStatus.submitted,
          submittedAt: '',
          updatedAt: '',
          contentHash: '',
        ),
      );

      double cVal = 0.25;
      if (match.verification != null) {
        cVal = (match.verification!.totalScore / 100.0).clamp(0.25, 1.0);
      }

      double bVal = 0.70;
      if (req.minLevel == ProficiencyLevel.expert) {
        bVal = 0.95;
      } else if (req.minLevel == ProficiencyLevel.advanced) {
        bVal = 0.80;
      } else {
        bVal = 0.65;
      }

      return DualRadarDataPoint(
        label: req.skillName?.split(' ').first ?? req.skillId,
        candidateValue: cVal,
        benchmarkValue: bVal,
      );
    }).toList();

    // Calculate match score
    double totalWeight = 0;
    double weightedScore = 0;
    for (int i = 0; i < comparisonData.length; i++) {
      final req = jobRole.requiredSkills[i];
      final dp = comparisonData[i];
      weightedScore += (dp.candidateValue / dp.benchmarkValue).clamp(0.0, 1.0) * req.weight;
      totalWeight += req.weight;
    }
    final int matchPercentage = totalWeight > 0 ? ((weightedScore / totalWeight) * 100).round() : 92;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 900;
        final isMobile = constraints.maxWidth < 600;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Candidate vs Benchmark Alignment',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('Dual-radar overlay comparing verified student competency against industry job role requirements',
                  style: TextStyle(
                      fontSize: 12,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
              const SizedBox(height: 18),

              // Selectors Card
              Container(
                padding: EdgeInsets.all(isMobile ? 14 : 20),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                ),
                child: isMobile
                    ? Column(
                        children: [
                          DropdownButtonFormField<String>(
                            value: _selectedCandidateId,
                            dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                            decoration: const InputDecoration(labelText: 'Select Verified Candidate'),
                            items: students.map((s) {
                              return DropdownMenuItem(
                                  value: s.id,
                                  child: Text('${s.name} (${s.institution})', overflow: TextOverflow.ellipsis));
                            }).toList(),
                            onChanged: (v) => setState(() => _selectedCandidateId = v),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _selectedJobRoleId,
                            dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                            decoration: const InputDecoration(labelText: 'Target Benchmark Role'),
                            items: provider.jobRoles.map((j) {
                              return DropdownMenuItem(value: j.id, child: Text(j.title, overflow: TextOverflow.ellipsis));
                            }).toList(),
                            onChanged: (v) => setState(() => _selectedJobRoleId = v),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedCandidateId,
                              dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                              decoration: const InputDecoration(labelText: 'Select Verified Candidate'),
                              items: students.map((s) {
                                return DropdownMenuItem(
                                    value: s.id,
                                    child: Text('${s.name} (${s.institution})', overflow: TextOverflow.ellipsis));
                              }).toList(),
                              onChanged: (v) => setState(() => _selectedCandidateId = v),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedJobRoleId,
                              dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                              decoration: const InputDecoration(labelText: 'Target Benchmark Role'),
                              items: provider.jobRoles.map((j) {
                                return DropdownMenuItem(
                                    value: j.id, child: Text(j.title, overflow: TextOverflow.ellipsis));
                              }).toList(),
                              onChanged: (v) => setState(() => _selectedJobRoleId = v),
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 20),

              // Responsive Dual Radar & Analysis Panes
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _buildRadarCard(candidate, jobRole, matchPercentage, comparisonData, isDark, isMobile)),
                    const SizedBox(width: 20),
                    Expanded(flex: 5, child: _buildGapAnalysisCard(jobRole, studentEvidences, candidate, provider, isDark, isMobile)),
                  ],
                )
              else
                Column(
                  children: [
                    _buildRadarCard(candidate, jobRole, matchPercentage, comparisonData, isDark, isMobile),
                    const SizedBox(height: 20),
                    _buildGapAnalysisCard(jobRole, studentEvidences, candidate, provider, isDark, isMobile),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRadarCard(User candidate, JobRole jobRole, int matchPercentage,
      List<DualRadarDataPoint> comparisonData, bool isDark, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Dual Radar Matrix', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('$matchPercentage% Match',
                    style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: DualRadarOverlayWidget(
              data: comparisonData,
              candidateName: candidate.name,
              roleTitle: jobRole.title,
              size: isMobile ? 240 : 280,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGapAnalysisCard(JobRole jobRole, List<Evidence> studentEvidences, User candidate,
      PassportProvider provider, bool isDark, bool isMobile) {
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
          const Text('Competency Gap Analysis', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text('Skill requirement breakdown vs benchmark',
              style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
          const Divider(height: 20),

          ...jobRole.requiredSkills.map((req) {
            final match = studentEvidences.firstWhere(
              (e) => e.skillId == req.skillId,
              orElse: () => Evidence(
                id: '',
                userId: '',
                studentName: '',
                studentAvatar: '',
                studentEmail: '',
                department: '',
                skillId: '',
                skillName: '',
                skillCategory: '',
                type: EvidenceType.repository,
                title: '',
                description: '',
                fileRef: '',
                status: EvidenceStatus.submitted,
                submittedAt: '',
                updatedAt: '',
                contentHash: '',
              ),
            );

            final hasVerified = match.verification != null;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    hasVerified ? Icons.check_circle : Icons.warning_amber,
                    color: hasVerified ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(req.skillName ?? req.skillId,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                        Text('Req: ${req.minLevel.displayName} • ${(req.weight * 100).round()}% wt',
                            style: const TextStyle(fontSize: 10, color: Color(0xFF818CF8))),
                      ],
                    ),
                  ),
                  Text(
                    hasVerified ? '${match.verification!.totalScore} pts' : 'Pending',
                    style: TextStyle(
                      color: hasVerified ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.bookmark_added, size: 16),
              label: const Text('Add to Interview Shortlist'),
              onPressed: () {
                provider.toggleShortlistCandidate(candidate.id);
              },
            ),
          ),
        ],
      ),
    );
  }
}
