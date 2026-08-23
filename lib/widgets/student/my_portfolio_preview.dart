import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/evidence_model.dart';
import '../common/radar_chart.dart';

class MyPortfolioPreview extends StatelessWidget {
  const MyPortfolioPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final user = provider.currentUser;
    final isDark = provider.isDarkMode;
    final myVerified = provider.evidences.where((e) => e.userId == user.id && e.status == EvidenceStatus.approved).toList();
    final projectEvidences = myVerified.where((e) => e.type == EvidenceType.repository || e.type == EvidenceType.projectUrl).toList();

    final List<RadarChartDataPoint> radarData = provider.skills.take(6).map((skill) {
      final match = myVerified.firstWhere(
        (e) => e.skillId == skill.id,
        orElse: () => myVerified.isNotEmpty
            ? myVerified.first
            : Evidence(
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
      }
      return RadarChartDataPoint(label: skill.name.split(' ').first, value: val);
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Center(
            child: Container(
              maxWidth: 900,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF142236) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
              ),
              padding: EdgeInsets.all(isMobile ? 18 : 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Profile Banner
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: NetworkImage(user.avatarUrl),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF15803D).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text('CRYPTOGRAPHIC PASSPORT',
                                      style: TextStyle(color: Color(0xFF15803D), fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(user.institution ?? 'Tech Institute of Science',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF2D5F8A), fontWeight: FontWeight.w600)),
                            if (user.bio != null)
                              Text(user.bio!, style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600])),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),

                  // Radar & Credentials Grid
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Competency Radar Matrix', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            Center(child: RadarChartWidget(data: radarData, size: isMobile ? 200 : 230)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 7,
                        child: _buildCredentialsList(myVerified, isDark),
                      ),
                    ],
                  ),

                  // Verified Projects & Proof of Work
                  if (projectEvidences.isNotEmpty) ...[
                    const Divider(height: 32),
                    const Text('Verified Projects & Proof of Work', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...projectEvidences.map((ev) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0D1B2A) : const Color(0xFFF4F6F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(ev.skillName, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2D5F8A))),
                                Chip(
                                  label: Text('${ev.verification?.totalScore ?? 95} pts', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(ev.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(ev.description, style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600]), maxLines: 2, overflow: TextOverflow.ellipsis),
                            if (ev.externalUrl != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.code, size: 14, color: Colors.blue),
                                  const SizedBox(width: 6),
                                  Text(ev.externalUrl!, style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Colors.blue)),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCredentialsList(List<Evidence> myVerified, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Faculty-Verified Competencies', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...myVerified.map((ev) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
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
                      Text(ev.skillName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), overflow: TextOverflow.ellipsis),
                      Text(ev.title, style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[400] : Colors.grey[600]), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Text('${ev.verification?.totalScore ?? 95} pts', style: const TextStyle(color: Color(0xFF15803D), fontWeight: FontWeight.bold, fontSize: 11)),
              ],
            ),
          );
        }),
      ],
    );
  }
}
