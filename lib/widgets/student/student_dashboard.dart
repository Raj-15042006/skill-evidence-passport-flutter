import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';
import '../common/radar_chart.dart';
import '../common/status_badge.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final user = provider.currentUser;
    final isDark = provider.isDarkMode;

    final myEvidences = provider.evidences.where((e) => e.userId == user.id).toList();
    final verifiedEvidences = myEvidences.where((e) => e.status == EvidenceStatus.approved).toList();
    final pendingEvidences = myEvidences.where((e) => e.status == EvidenceStatus.inReview || e.status == EvidenceStatus.submitted).toList();

    // Calculate Radar Data
    final List<RadarChartDataPoint> radarData = provider.skills.take(6).map((skill) {
      final match = verifiedEvidences.firstWhere(
        (e) => e.skillId == skill.id,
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
          submittedAt: DateTime.now(),
          updatedAt: DateTime.now(),
          contentHash: '',
        ),
      );

      double val = 0.3;
      if (match.verification != null) {
        val = (match.verification!.totalScore / 100.0).clamp(0.3, 1.0);
      } else if (match.aiScore != null) {
        val = match.aiScore!.confidenceScore.clamp(0.3, 1.0);
      }

      return RadarChartDataPoint(
        label: skill.name.split(' ').first,
        value: val,
      );
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Clean Page Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Student Passport Dashboard',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${user.name} · ${user.department ?? "Computer Science"} · ${user.institution ?? "Tech Institute of Science"}',
                        style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF8FA3B8) : const Color(0xFF5A738A)),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.school, size: 14),
                        label: const Text('Academic Profile'),
                        onPressed: () => provider.setActiveView('academic-profile'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add, size: 14),
                        label: const Text('Add Evidence'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A5F),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => provider.setActiveView('upload-evidence'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Stat Cards Row
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      label: 'Verified Competencies',
                      value: '${verifiedEvidences.length}',
                      subtitle: 'Faculty approved',
                      icon: Icons.verified,
                      isDark: isDark,
                      onTap: () => provider.setActiveView('my-evidence'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      label: 'Pending Review',
                      value: '${pendingEvidences.length}',
                      subtitle: 'Awaiting faculty',
                      icon: Icons.pending_actions,
                      isDark: isDark,
                      onTap: () => provider.setActiveView('my-evidence'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      label: 'Active Verifiers',
                      value: '4',
                      subtitle: 'Accredited faculty',
                      icon: Icons.supervisor_account,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Main Grid: Radar + Recent Submissions
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left: Competency Matrix
                  Expanded(
                    flex: 5,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF142236) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Competency Matrix', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              TextButton(
                                onPressed: () => provider.setActiveView('portfolio-preview'),
                                child: const Text('View Portfolio →', style: TextStyle(fontSize: 11)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Center(child: RadarChartWidget(data: radarData, size: 210)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),

                  // Right: Recent Submissions
                  Expanded(
                    flex: 7,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF142236) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Recent Submissions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              TextButton(
                                onPressed: () => provider.setActiveView('my-evidence'),
                                child: Text('View All (${myEvidences.length})', style: const TextStyle(fontSize: 11)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          if (myEvidences.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: Text('No evidence submitted yet.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              ),
                            )
                          else
                            ...myEvidences.take(5).map((ev) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF0D1B2A) : const Color(0xFFF4F6F9),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(ev.skillName, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2D5F8A))),
                                          const SizedBox(height: 2),
                                          Text(ev.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ),
                                    StatusBadgeWidget(status: ev.status),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required String subtitle,
    required IconData icon,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF142236) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3A5F).withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFF1E3A5F), size: 22),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(label, style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600], fontWeight: FontWeight.w600)),
                Text(subtitle, style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
