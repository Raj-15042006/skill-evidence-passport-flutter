import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/college_model.dart';
import '../../services/college_service.dart';

class AcademicProfileModal extends StatefulWidget {
  const AcademicProfileModal({super.key});

  @override
  State<AcademicProfileModal> createState() => _AcademicProfileModalState();
}

class _AcademicProfileModalState extends State<AcademicProfileModal> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _rollCtrl;
  late TextEditingController _degreeCtrl;
  late TextEditingController _deptCtrl;
  late TextEditingController _cgpaCtrl;
  late TextEditingController _collegeSearchCtrl;
  int _semester = 8;
  int _gradYear = 2025;
  String _selectedCollegeName = '';
  String _selectedCollegeCity = '';
  String _selectedCollegeState = '';
  List<IndianCollege> _searchResults = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<PassportProvider>().currentUser;
    _nameCtrl = TextEditingController(text: user.name);
    _emailCtrl = TextEditingController(text: user.email);
    _rollCtrl = TextEditingController(text: user.rollNumber ?? '210050089');
    _degreeCtrl = TextEditingController(text: user.degree ?? 'B.Tech Computer Science & Engineering');
    _deptCtrl = TextEditingController(text: user.department ?? 'Computer Science & Engineering');
    _cgpaCtrl = TextEditingController(text: user.cgpa?.toString() ?? '9.42');
    _selectedCollegeName = user.institution ?? 'Indian Institute of Technology Bombay (IIT Bombay)';
    _selectedCollegeCity = user.collegeCity ?? 'Mumbai';
    _selectedCollegeState = user.collegeState ?? 'Maharashtra';
    _collegeSearchCtrl = TextEditingController(text: _selectedCollegeName);
    _semester = user.currentSemester ?? 8;
    _gradYear = user.graduationYear ?? 2025;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _rollCtrl.dispose();
    _degreeCtrl.dispose();
    _deptCtrl.dispose();
    _cgpaCtrl.dispose();
    _collegeSearchCtrl.dispose();
    super.dispose();
  }

  void _searchCollege(String query) {
    if (query.length < 2) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() {
      _isSearching = true;
      _searchResults = CollegeService.searchLocalColleges(query, limit: 6);
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogWidth = min(screenWidth * 0.92, 650.0);

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: dialogWidth,
        maxHeight: MediaQuery.of(context).size.height * 0.90,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.school, color: Color(0xFF6366F1), size: 22),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Academic Profile & Institution',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(height: 18),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(labelText: 'Institutional Email'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _rollCtrl,
                          decoration: const InputDecoration(labelText: 'Roll / Reg. Number'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _cgpaCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'CGPA (10.0 scale)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _degreeCtrl,
                    decoration: const InputDecoration(labelText: 'Degree / Program'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _deptCtrl,
                    decoration: const InputDecoration(labelText: 'Academic Department'),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _semester,
                          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                          decoration: const InputDecoration(labelText: 'Semester'),
                          items: List.generate(8, (i) => i + 1)
                              .map((s) => DropdownMenuItem(value: s, child: Text('Sem $s')))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _semester = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _gradYear,
                          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                          decoration: const InputDecoration(labelText: 'Graduation'),
                          items: [2024, 2025, 2026, 2027, 2028]
                              .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _gradYear = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // College Autocomplete Search
                  const Text('College / University Institution Search', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _collegeSearchCtrl,
                    onChanged: _searchCollege,
                    decoration: InputDecoration(
                      hintText: 'Search 43,000+ Indian Colleges (IIT, NIT, DTU, etc.)...',
                      prefixIcon: const Icon(Icons.search, size: 18),
                      suffixIcon: _isSearching
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: Padding(
                                padding: EdgeInsets.all(10),
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : null,
                    ),
                  ),

                  // Autocomplete dropdown suggestions
                  if (_searchResults.isNotEmpty) ...[
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        children: _searchResults.map((col) {
                          return ListTile(
                            dense: true,
                            title: Text(col.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            subtitle: Text('${col.city}, ${col.state} • ${col.tier}', style: const TextStyle(fontSize: 10)),
                            onTap: () {
                              setState(() {
                                _selectedCollegeName = col.name;
                                _selectedCollegeCity = col.city;
                                _selectedCollegeState = col.state;
                                _collegeSearchCtrl.text = col.name;
                                _searchResults = [];
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.location_city, color: Color(0xFF818CF8), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Selected: $_selectedCollegeName\nLocation: $_selectedCollegeCity, $_selectedCollegeState',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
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
                    final user = provider.currentUser;
                    final updated = user.copyWith(
                      name: _nameCtrl.text,
                      email: _emailCtrl.text,
                      rollNumber: _rollCtrl.text,
                      degree: _degreeCtrl.text,
                      department: _deptCtrl.text,
                      cgpa: double.tryParse(_cgpaCtrl.text) ?? 9.0,
                      currentSemester: _semester,
                      graduationYear: _gradYear,
                      institution: _selectedCollegeName,
                      collegeCity: _selectedCollegeCity,
                      collegeState: _selectedCollegeState,
                    );
                    provider.updateUserProfile(updated);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Save Profile'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
