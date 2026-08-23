import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';
import '../../models/evidence_model.dart';

class SidebarWidget extends StatelessWidget {
  final bool isDrawer;

  const SidebarWidget({super.key, this.isDrawer = false});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final isDark = provider.isDarkMode;
    final isCollapsed = !isDrawer && provider.sidebarCollapsed;
    final currentRole = provider.currentRole;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isDrawer ? 280 : (isCollapsed ? 70 : 250),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0D1B2A) : Colors.white,
        border: Border(
          right: BorderSide(
            color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9),
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            if (!isCollapsed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                child: Text(
                  '${currentRole.displayName.toUpperCase()} NAVIGATION',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                    color: isDark ? const Color(0xFF5A738A) : const Color(0xFF8FA3B8),
                  ),
                ),
              ),
            const SizedBox(height: 4),

            // Role-specific navigation items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: _buildNavItems(context, provider, isCollapsed),
              ),
            ),

            // Bottom Cryptographic status
            if (!isCollapsed) ...[
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF142236) : const Color(0xFFF4F6F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isDark ? const Color(0xFF1A2F45) : const Color(0xFFD8DEE9),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: provider.telemetry.auditLedgerStatus.name == 'healthy'
                            ? const Color(0xFF15803D)
                            : const Color(0xFF991B1B),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Audit Ledger',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      provider.telemetry.auditLedgerStatus.name == 'healthy' ? 'VERIFIED' : 'TAMPERED',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: provider.telemetry.auditLedgerStatus.name == 'healthy'
                            ? const Color(0xFF15803D)
                            : const Color(0xFF991B1B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildNavItems(BuildContext context, PassportProvider provider, bool isCollapsed) {
    switch (provider.currentRole) {
      case UserRole.student:
        return [
          _navTile(
            context: context,
            provider: provider,
            id: 'dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard,
            label: 'Student Dashboard',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'browse-skills',
            icon: Icons.search,
            activeIcon: Icons.search,
            label: 'Browse Skills & Projects',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'upload-evidence',
            icon: Icons.cloud_upload_outlined,
            activeIcon: Icons.cloud_upload,
            label: 'Upload Evidence',
            isCollapsed: isCollapsed,
            highlight: true,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'my-evidence',
            icon: Icons.folder_shared_outlined,
            activeIcon: Icons.folder_shared,
            label: 'My Evidence History',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'growth-timeline',
            icon: Icons.timeline_outlined,
            activeIcon: Icons.timeline,
            label: 'Skill Growth Timeline',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'portfolio-preview',
            icon: Icons.badge_outlined,
            activeIcon: Icons.badge,
            label: 'Digital Passport',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'academic-profile',
            icon: Icons.school_outlined,
            activeIcon: Icons.school,
            label: 'Academic Curriculum & Track',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'portfolio-privacy',
            icon: Icons.shield_outlined,
            activeIcon: Icons.shield,
            label: 'Privacy & Sharing',
            isCollapsed: isCollapsed,
          ),
        ];

      case UserRole.verifier:
        final queueCount = provider.evidences.where((e) => e.status == EvidenceStatus.inReview || e.status == EvidenceStatus.submitted).length;
        return [
          _navTile(
            context: context,
            provider: provider,
            id: 'dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard,
            label: 'Verifier Overview',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'verification-queue',
            icon: Icons.rate_review_outlined,
            activeIcon: Icons.rate_review,
            label: 'Pending Queue',
            badge: queueCount > 0 ? '$queueCount' : null,
            isCollapsed: isCollapsed,
            highlight: true,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'rubric-management',
            icon: Icons.rule_outlined,
            activeIcon: Icons.rule,
            label: 'Rubric Criteria',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'verification-history',
            icon: Icons.history_outlined,
            activeIcon: Icons.history,
            label: 'Decisions History',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'job-roles',
            icon: Icons.work_outline,
            activeIcon: Icons.work,
            label: 'Industry Roles',
            isCollapsed: isCollapsed,
          ),
        ];

      case UserRole.recruiter:
        final shortlistCount = provider.shortlistedCandidateIds.length;
        return [
          _navTile(
            context: context,
            provider: provider,
            id: 'dashboard',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard,
            label: 'Recruiter Radar',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'candidate-search',
            icon: Icons.person_search_outlined,
            activeIcon: Icons.person_search,
            label: 'Talent Search',
            isCollapsed: isCollapsed,
            highlight: true,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'candidate-comparison',
            icon: Icons.compare_arrows_outlined,
            activeIcon: Icons.compare_arrows,
            label: 'Compare Candidates',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'shortlist',
            icon: Icons.bookmark_border,
            activeIcon: Icons.bookmark,
            label: 'Shortlisted Pool',
            badge: shortlistCount > 0 ? '$shortlistCount' : null,
            isCollapsed: isCollapsed,
          ),
        ];

      case UserRole.admin:
        return [
          _navTile(
            context: context,
            provider: provider,
            id: 'overview',
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard,
            label: 'Admin Operations',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'taxonomy-management',
            icon: Icons.account_tree_outlined,
            activeIcon: Icons.account_tree,
            label: 'Taxonomy Governance',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'job-role-management',
            icon: Icons.business_center_outlined,
            activeIcon: Icons.business_center,
            label: 'Role Benchmarks',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'user-management',
            icon: Icons.people_outline,
            activeIcon: Icons.people,
            label: 'User Accounts',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'audit-log',
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long,
            label: 'Cryptographic Ledger',
            isCollapsed: isCollapsed,
          ),
          _navTile(
            context: context,
            provider: provider,
            id: 'telemetry',
            icon: Icons.analytics_outlined,
            activeIcon: Icons.analytics,
            label: 'System Telemetry',
            isCollapsed: isCollapsed,
          ),
        ];
    }
  }

  Widget _navTile({
    required BuildContext context,
    required PassportProvider provider,
    required String id,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isCollapsed,
    String? badge,
    bool highlight = false,
  }) {
    final isActive = provider.activeView == id;
    final isDark = provider.isDarkMode;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Tooltip(
        message: isCollapsed ? label : '',
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            provider.setActiveView(id);
            if (isDrawer) {
              Navigator.of(context).pop();
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? 12 : 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: isActive
                  ? const Color(0xFF1E3A5F)
                  : (highlight ? const Color(0xFF1E3A5F).withOpacity(0.08) : Colors.transparent),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  size: 18,
                  color: isActive
                      ? Colors.white
                      : (isDark ? const Color(0xFF8FA3B8) : const Color(0xFF5A738A)),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                        color: isActive
                            ? Colors.white
                            : (isDark ? Colors.white70 : const Color(0xFF1E293B)),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isActive ? Colors.white.withOpacity(0.2) : const Color(0xFF1E3A5F),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
