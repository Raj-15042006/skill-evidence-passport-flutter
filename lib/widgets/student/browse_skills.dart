import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/skill_model.dart';
import '../../models/education_stream_model.dart';
import '../../services/education_streams_data.dart';

class BrowseSkills extends StatefulWidget {
  const BrowseSkills({super.key});

  @override
  State<BrowseSkills> createState() => _BrowseSkillsState();
}

class _BrowseSkillsState extends State<BrowseSkills> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedStream = 'All';
  String _activeTab = 'skills'; // 'skills' | 'projects'

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;

    final categories = ['All', ...provider.skills.map((s) => s.category).toSet()];
    final allProjects = EducationStreamsData.getAllProjects();

    final filteredSkills = provider.skills.where((skill) {
      final matchesCat = _selectedCategory == 'All' || skill.category == _selectedCategory;
      final matchesStream = _selectedStream == 'All' ||
          skill.streamCode == _selectedStream ||
          (skill.domain != null && skill.domain!.toLowerCase().contains(_selectedStream.toLowerCase().replaceAll('btech-', '')));
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          skill.name.toLowerCase().contains(q) ||
          skill.description.toLowerCase().contains(q) ||
          (skill.keywords?.any((k) => k.toLowerCase().contains(q)) ?? false);
      return matchesCat && matchesStream && matchesSearch;
    }).toList();

    final filteredProjects = allProjects.where((proj) {
      final matchesStream = _selectedStream == 'All' || proj.streamCode == _selectedStream;
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          proj.title.toLowerCase().contains(q) ||
          proj.description.toLowerCase().contains(q) ||
          proj.techStack.any((t) => t.toLowerCase().contains(q));
      return matchesStream && matchesSearch;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Competency Ontology & Curated Projects', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    'Standardized academic criteria and capstone projects across engineering streams',
                    style: TextStyle(color: isDark ? const Color(0xFF8FA3B8) : const Color(0xFF5A738A), fontSize: 12),
                  ),
                ],
              ),
              // Segmented Toggle
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF142236) : const Color(0xFFF4F6F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => setState(() => _activeTab = 'skills'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: _activeTab == 'skills' ? const Color(0xFF1E3A5F) : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Skills (${provider.skills.length})',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _activeTab == 'skills' ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[700])),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _activeTab = 'projects'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: _activeTab == 'projects' ? const Color(0xFF1E3A5F) : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Projects (${allProjects.length})',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _activeTab == 'projects' ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[700])),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Filters Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF142236) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: const InputDecoration(
                          hintText: 'Search competencies, tech stack, or projects...',
                          prefixIcon: Icon(Icons.search, size: 18),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _selectedStream,
                      dropdownColor: isDark ? const Color(0xFF142236) : Colors.white,
                      underline: const SizedBox(),
                      items: [
                        const DropdownMenuItem(value: 'All', child: Text('All Education Streams', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                        ...EducationStreamsData.streams.map((st) {
                          return DropdownMenuItem(value: st.code, child: Text('${st.name} (${st.code})', style: const TextStyle(fontSize: 12)));
                        }),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedStream = val);
                      },
                    ),
                  ],
                ),
                if (_activeTab == 'skills') ...[
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: categories.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(cat),
                            selected: isSelected,
                            selectedColor: const Color(0xFF1E3A5F),
                            onSelected: (val) => setState(() => _selectedCategory = cat),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // SKILLS GRID
          if (_activeTab == 'skills') ...[
            Text('Showing ${filteredSkills.length} competencies', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isWide ? 2 : 1,
                    childAspectRatio: isWide ? 2.4 : 2.0,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filteredSkills.length,
                  itemBuilder: (context, idx) {
                    final skill = filteredSkills[idx];
                    return Card(
                      color: isDark ? const Color(0xFF142236) : Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(skill.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
                                ),
                                Chip(label: Text(skill.category, style: const TextStyle(fontSize: 9)), padding: EdgeInsets.zero),
                              ],
                            ),
                            Text(skill.description, style: TextStyle(fontSize: 11, color: isDark ? Colors.grey[300] : Colors.grey[700]), maxLines: 2, overflow: TextOverflow.ellipsis),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${skill.rubricCriteria.length} Criteria', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.add, size: 12),
                                  label: const Text('Submit Evidence'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E3A5F),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  ),
                                  onPressed: () {
                                    provider.setActiveView('upload-evidence');
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],

          // PROJECTS GRID
          if (_activeTab == 'projects') ...[
            Text('Showing ${filteredProjects.length} curated capstone projects', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            const SizedBox(height: 12),
            ...filteredProjects.map((proj) {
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
                          Row(
                            children: [
                              Chip(label: Text(proj.category, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)), padding: EdgeInsets.zero),
                              const SizedBox(width: 8),
                              Text(proj.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Chip(label: Text(proj.difficulty, style: const TextStyle(fontSize: 10)), padding: EdgeInsets.zero),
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
        ],
      ),
    );
  }
}
