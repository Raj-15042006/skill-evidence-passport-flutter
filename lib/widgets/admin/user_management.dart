import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';

class UserManagement extends StatelessWidget {
  const UserManagement({super.key});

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
                  const Text('User Directory & Role Governance',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('Manage academic role assignments, permissions, and institution profiles',
                      style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                ],
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.person_add),
                label: const Text('Provision New User'),
                onPressed: () {
                  provider.showToast('User provisioning interface ready', backgroundColor: const Color(0xFF6366F1));
                },
              ),
            ],
          ),
          const SizedBox(height: 24),

          ...provider.users.map((user) {
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: NetworkImage(user.avatarUrl),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(user.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                            const SizedBox(width: 8),
                            _roleBadge(user.role),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${user.email} • ${user.institution ?? 'National Directorate'}',
                            style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                      foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                    onPressed: () => provider.login(user.id),
                    child: const Text('Impersonate Persona', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _roleBadge(UserRole role) {
    Color c;
    switch (role) {
      case UserRole.student:
        c = const Color(0xFF6366F1);
        break;
      case UserRole.verifier:
        c = const Color(0xFF10B981);
        break;
      case UserRole.recruiter:
        c = const Color(0xFF0EA5E9);
        break;
      case UserRole.admin:
        c = const Color(0xFFF59E0B);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(role.displayName,
          style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.w800)),
    );
  }
}
