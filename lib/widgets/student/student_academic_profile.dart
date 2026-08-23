import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../services/education_streams_data.dart';
import '../../models/education_stream_model.dart';
import '../../models/skill_model.dart';
import '../common/academic_profile_modal.dart';

class StudentAcademicProfile extends StatefulWidget {
  const StudentAcademicProfile({super.key});

  @override
  State<StudentAcademicProfile> createState() => _StudentAcademicProfileState();
}

class _StudentAcademicProfileState extends State<StudentAcademicProfile> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final user = provider.currentUser;
    final isDark = provider.isDarkMode;
    final selectedStreamCode = provider.selectedStreamCode;
    final streamSkills = provider.getSkillsForStream(selectedStreamCode);
    final streamProjects = provider.getProjectsForStream(selectedStreamCode);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Hero Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF0D1B2A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1A2F45)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Academic Curriculum & Stream Pathway',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFA8BDD0)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.department ?? 'Computer Science & Engineering',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.institution ?? "Tech Institute of Science"} · Class of ${user.graduationYear ?? 2025}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF8FA3B8)),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A5F),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit Profile'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => const AcademicProfileModal(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Bar
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF142236) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorColor: const Color(0xFF1E3A5F),
                indicatorWeight: 3,
                labelColor: isDark ? Colors.white : const Color(0xFF1E3A5F),
                unselectedLabelColor: Colors.grey,
                tabs: [
                  const Tab(icon: Icon(Icons.account_balance, size: 18), text: '1. Enrollment'),
                  const Tab(icon: Icon(Icons.menu_book, size: 18), text: '2. Subject Matrix'),
                  Tab(icon: const Icon(Icons.rocket_launch, size: 18), text: '3. Stream Skills & Projects (${streamSkills.length}/${streamProjects.length})'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Views Container
            SizedBox(
              height: 600,
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Enrollment
                  _buildEnrollmentTab(user, isDark),

                  // Tab 2: Subject Matrix
                  _buildSubjectMatrixTab(isDark),

                  // Tab 3: Stream Skills & Projects
                  _buildStreamSkillsAndProjectsTab(provider, streamSkills, streamProjects, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnrollmentTab(user, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF142236) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
      ),
      child: ListView(
        children: [
          const Text('University & Degree Enrollment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Divider(height: 24),
          _profileItem('Student Name', user.name, Icons.person, isDark),
          _profileItem('Institutional Email', user.email, Icons.email, isDark),
          _profileItem('University Enrollment / Roll No.', user.rollNumber ?? '2023CSE1042', Icons.badge, isDark),
          _profileItem('Enrolled Degree', user.department ?? 'B.Tech in Computer Science & Engineering', Icons.school, isDark),
          _profileItem('College / University', user.institution ?? 'Indian Institute of Technology Bombay', Icons.location_city, isDark),
          _profileItem('Academic Level', '3rd Year (Semester 5 & 6)', Icons.calendar_today, isDark),
          _profileItem('Cumulative CGPA', '8.95 / 10.0', Icons.grade, isDark),
          _profileItem('Graduation Year', '${user.graduationYear ?? 2025}', Icons.celebration, isDark),
        ],
      ),
    );
  }

  Widget _buildSubjectMatrixTab(bool isDark) {
    final subjects = [
      {'code': 'CS301', 'name': 'Design & Analysis of Algorithms (DAA)', 'credits': '4', 'status': 'Completed'},
      {'code': 'CS302', 'name': 'Computer Networks & Protocols (TCP/IP)', 'credits': '4', 'status': 'Completed'},
      {'code': 'CS303', 'name': 'Artificial Intelligence & Machine Learning', 'credits': '4', 'status': 'In Progress'},
      {'code': 'CS304', 'name': 'Full-Stack Web Technologies (React/Node)', 'credits': '3', 'status': 'Completed'},
      {'code': 'CS305', 'name': 'Compiler Design & Language Processors', 'credits': '4', 'status': 'Pending'},
      {'code': 'CS306', 'name': 'Cryptography & Information Security', 'credits': '4', 'status': 'Pending'},
      {'code': 'CS307', 'name': 'Cloud Computing & Microservices', 'credits': '3', 'status': 'In Progress'},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF142236) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
      ),
      child: ListView.separated(
        itemCount: subjects.length,
        separatorBuilder: (_, __) => const Divider(height: 16),
        itemBuilder: (context, idx) {
          final s = subjects[idx];
          final isDone = s['status'] == 'Completed';
          final isProgress = s['status'] == 'In Progress';

          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDone ? const Color(0xFF15803D).withOpacity(0.1) : const Color(0xFF1E3A5F).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(s['code']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            title: Text(s['name']!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            subtitle: Text('${s['credits']} Credits', style: const TextStyle(fontSize: 11, color: Colors.grey)),
            trailing: Chip(
              label: Text(s['status']!, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isDone ? const Color(0xFF15803D) : isProgress ? Colors.amber[800] : Colors.grey)),
              backgroundColor: isDone ? const Color(0xFFF0FDF4) : isProgress ? const Color(0xFFFFFBEB) : Colors.grey[100],
              padding: EdgeInsets.zero,
            ),
          );
        },
      ),
    );
  }

  Widget _buildStreamSkillsAndProjectsTab(PassportProvider provider, List<Skill> streamSkills, List<ProjectShowcase> streamProjects, bool isDark) {
    return ListView(
      children: [
        // Stream Selector
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Curated Competency & Capstone Track', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              value: provider.selectedStreamCode,
              dropdownColor: isDark ? const Color(0xFF142236) : Colors.white,
              underline: const SizedBox(),
              items: EducationStreamsData.streams.map((st) {
                return DropdownMenuItem(
                  value: st.code,
                  child: Text('${st.name} (${st.code})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) provider.setSelectedStreamCode(val);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Section: Skills
        const Text('Stream Skills Matrix', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D5F8A))),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: streamSkills.map((sk) {
            return ActionChip(
              avatar: const Icon(Icons.code, size: 14),
              label: Text(sk.name, style: const TextStyle(fontSize: 11)),
              onPressed: () {
                provider.setActiveView('upload-evidence');
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 24),

        // Section: Curated Projects
        const Text('Curated Projects Done & Proofs of Work', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D5F8A))),
        const SizedBox(height: 8),
        ...streamProjects.map((proj) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: isDark ? const Color(0xFF142236) : Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(proj.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                      Chip(
                        label: Text(proj.difficulty, style: const TextStyle(fontSize: 10)),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(proj.description, style: TextStyle(fontSize: 12, color: isDark ? Colors.grey[300] : Colors.grey[700])),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 4,
                    children: proj.techStack.map((t) => Chip(label: Text(t, style: const TextStyle(fontSize: 9)), padding: EdgeInsets.zero)).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (proj.githubUrl != null)
                        Text('GitHub: ${proj.githubUrl}', style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Colors.blue)),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.upload, size: 14),
                        label: const Text('Submit Proof'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A5F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onPressed: () {
                          provider.setPrefilledProjectData({
                            'skillId': proj.suggestedSkillIds.first,
                            'title': proj.title,
                            'description': proj.description,
                            'url': proj.githubUrl ?? '',
                          });
                          provider.setActiveView('upload-evidence');
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _profileItem(String label, String value, IconData icon, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF2D5F8A)),
          const SizedBox(width: 12),
          SizedBox(
            width: 180,
            child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.grey[400] : Colors.grey[600])),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}
