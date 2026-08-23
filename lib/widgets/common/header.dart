import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';
import 'academic_profile_modal.dart';
import 'guided_tour_modal.dart';

class HeaderWidget extends StatelessWidget {
  const HeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final user = provider.currentUser;
    final isDark = provider.isDarkMode;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 768;

        return Container(
          height: 64,
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            border: Border(
              bottom: BorderSide(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              ),
            ),
          ),
          child: Row(
            children: [
              // Mobile Drawer Trigger or Desktop Sidebar Toggle
              if (isMobile)
                IconButton(
                  icon: const Icon(Icons.menu, size: 22),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  tooltip: 'Open Menu',
                )
              else
                IconButton(
                  icon: Icon(
                    provider.sidebarCollapsed ? Icons.menu : Icons.menu_open,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                  onPressed: provider.toggleSidebar,
                  tooltip: 'Toggle Sidebar',
                ),
              const SizedBox(width: 8),

              // Logo & Title
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.verified_user, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isMobile ? 'Skill Passport' : 'Skill Evidence Passport',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!isMobile)
                      Text(
                        'AI-Screened & Cryptographically Verified',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        ),
                      ),
                  ],
                ),
              ),

              const Spacer(),

              // Persona Switcher (Full Dropdown on desktop, Compact Icon/Menu on mobile)
              if (!isMobile) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<UserRole>(
                      value: provider.currentRole,
                      dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                      icon: const Icon(Icons.arrow_drop_down, size: 18),
                      items: UserRole.values.map((role) {
                        return DropdownMenuItem<UserRole>(
                          value: role,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_getRoleIcon(role), size: 14, color: _getRoleColor(role)),
                              const SizedBox(width: 6),
                              Text(
                                role.displayName,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (newRole) {
                        if (newRole != null) {
                          provider.switchRole(newRole);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Tour Button
                IconButton(
                  icon: const Icon(Icons.help_outline, size: 20, color: Color(0xFF818CF8)),
                  tooltip: 'Interactive Tour',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => const GuidedTourModal(),
                    );
                  },
                ),

                // Theme Toggle
                IconButton(
                  icon: Icon(
                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    size: 20,
                    color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF475569),
                  ),
                  onPressed: provider.toggleTheme,
                  tooltip: 'Toggle Theme',
                ),
                const SizedBox(width: 6),
              ] else ...[
                // Mobile Persona Switcher Popup
                PopupMenuButton<UserRole>(
                  icon: Icon(_getRoleIcon(provider.currentRole), color: _getRoleColor(provider.currentRole), size: 22),
                  tooltip: 'Switch Persona',
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  onSelected: (role) => provider.switchRole(role),
                  itemBuilder: (_) => UserRole.values.map((role) {
                    return PopupMenuItem(
                      value: role,
                      child: Row(
                        children: [
                          Icon(_getRoleIcon(role), size: 16, color: _getRoleColor(role)),
                          const SizedBox(width: 8),
                          Text(role.displayName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                IconButton(
                  icon: Icon(
                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    size: 20,
                    color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF475569),
                  ),
                  onPressed: provider.toggleTheme,
                ),
              ],

              // User Avatar
              InkWell(
                onTap: () {
                  if (provider.currentRole == UserRole.student) {
                    showDialog(
                      context: context,
                      builder: (_) => const AcademicProfileModal(),
                    );
                  }
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundImage: NetworkImage(user.avatarUrl),
                        backgroundColor: const Color(0xFF6366F1),
                      ),
                      if (!isMobile) ...[
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                            ),
                            Text(
                              user.role.displayName,
                              style: const TextStyle(fontSize: 10, color: Color(0xFF818CF8)),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Logout Button
              IconButton(
                icon: const Icon(Icons.logout, size: 18, color: Color(0xFFEF4444)),
                tooltip: 'Logout',
                onPressed: provider.logout,
              ),
            ],
          ),
        );
      },
    );
  }

  static IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.student:
        return Icons.school;
      case UserRole.verifier:
        return Icons.fact_check;
      case UserRole.recruiter:
        return Icons.business_center;
      case UserRole.admin:
        return Icons.admin_panel_settings;
    }
  }

  static Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.student:
        return const Color(0xFF6366F1);
      case UserRole.verifier:
        return const Color(0xFF10B981);
      case UserRole.recruiter:
        return const Color(0xFF0EA5E9);
      case UserRole.admin:
        return const Color(0xFFF59E0B);
    }
  }
}
