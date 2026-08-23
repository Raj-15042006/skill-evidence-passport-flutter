import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Registration Form Controllers
  final _regNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regRollCtrl = TextEditingController();
  final _regDeptCtrl = TextEditingController(text: 'Computer Science & Engineering');
  final _regDegreeCtrl = TextEditingController(text: 'B.Tech in Computer Science');
  final _regCollegeCtrl = TextEditingController();
  int _regGradYear = 2026;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _regNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regRollCtrl.dispose();
    _regDeptCtrl.dispose();
    _regDegreeCtrl.dispose();
    _regCollegeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double cardWidth = constraints.maxWidth < 580 ? constraints.maxWidth : 580;

                return Container(
                  width: cardWidth,
                  decoration: BoxDecoration(
                    color: const Color(0xFF142236),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF1A2F45)),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // App Branding
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A5F),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF2D5F8A).withOpacity(0.4)),
                        ),
                        child: const Icon(Icons.verified, color: Color(0xFFA8BDD0), size: 28),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Skill Evidence Passport',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Verifiable Academic Competencies & Cryptographic Ledger',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8FA3B8),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Tabs: Sign In / Quick Demo vs Create Account
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D1B2A),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF1A2F45)),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          indicatorColor: const Color(0xFF1E3A5F),
                          indicatorWeight: 3,
                          labelColor: Colors.white,
                          unselectedLabelColor: const Color(0xFF8FA3B8),
                          tabs: const [
                            Tab(icon: Icon(Icons.login, size: 16), text: 'Sign In / Demo'),
                            Tab(icon: Icon(Icons.person_add, size: 16), text: 'Create Account'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Tab View
                      SizedBox(
                        height: 380,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildDemoSelectorTab(context, provider),
                            _buildRegisterTab(context, provider),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDemoSelectorTab(BuildContext context, PassportProvider provider) {
    return ListView(
      children: [
        const Text(
          'Select Demo Persona Account:',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF8FA3B8)),
        ),
        const SizedBox(height: 10),
        ...provider.users.map((u) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: const Color(0xFF0D1B2A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Color(0xFF1A2F45)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              leading: CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(u.avatarUrl),
              ),
              title: Text(u.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
              subtitle: Text(
                '${u.role.displayName} · ${u.department ?? "General"}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF8FA3B8)),
              ),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A5F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
                onPressed: () => provider.login(u.id),
                child: const Text('Sign In', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRegisterTab(BuildContext context, PassportProvider provider) {
    return ListView(
      children: [
        TextField(
          controller: _regNameCtrl,
          decoration: const InputDecoration(
            labelText: 'Full Name *',
            hintText: 'e.g. Arjun Mehta',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _regEmailCtrl,
          decoration: const InputDecoration(
            labelText: 'Institutional Email *',
            hintText: 'e.g. arjun@iitb.ac.in',
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _regDeptCtrl,
          decoration: const InputDecoration(
            labelText: 'Department / Specialization',
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E3A5F),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          onPressed: () {
            if (_regNameCtrl.text.isEmpty || _regEmailCtrl.text.isEmpty) {
              provider.showToast('Please enter name and email', backgroundColor: Colors.red);
              return;
            }
            final newUser = User(
              id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
              name: _regNameCtrl.text,
              email: _regEmailCtrl.text,
              role: UserRole.student,
              avatarUrl: 'https://api.dicebear.com/7.x/avataaars/svg?seed=${_regEmailCtrl.text}',
              department: _regDeptCtrl.text,
              institution: 'Tech Institute of Science',
              graduationYear: _regGradYear,
            );
            provider.updateUserProfile(newUser);
            provider.login(newUser.id);
          },
          child: const Text('Create Account & Enter Passport', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
