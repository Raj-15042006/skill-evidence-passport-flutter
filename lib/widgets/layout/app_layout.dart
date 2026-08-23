import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/passport_provider.dart';
import '../../models/user_model.dart';
import '../common/header.dart';
import '../common/sidebar.dart';

// Student persona screens
import '../student/student_dashboard.dart';
import '../student/browse_skills.dart';
import '../student/evidence_upload_wizard.dart';
import '../student/my_evidence_history.dart';
import '../student/skill_growth_timeline.dart';
import '../student/my_portfolio_preview.dart';
import '../student/portfolio_privacy_settings.dart';
import '../student/student_academic_profile.dart';

// Verifier persona screens
import '../verifier/verifier_dashboard.dart';
import '../verifier/verification_queue.dart';
import '../verifier/evidence_review_workspace.dart';
import '../verifier/rubric_management.dart';
import '../verifier/verification_history.dart';
import '../verifier/job_role_requirements.dart';

// Recruiter persona screens
import '../recruiter/recruiter_dashboard.dart';
import '../recruiter/candidate_search.dart';
import '../recruiter/candidate_comparison_view.dart';
import '../recruiter/shortlisted_candidates.dart';

// Admin persona screens
import '../admin/admin_overview.dart';
import '../admin/skill_taxonomy_management.dart';
import '../admin/job_role_management.dart';
import '../admin/user_management.dart';
import '../admin/audit_log_viewer.dart';
import '../admin/system_telemetry_dashboard.dart';

class AppLayout extends StatelessWidget {
  const AppLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PassportProvider>();
    final toast = provider.toast;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 768;

        return Scaffold(
          drawer: isMobile
              ? const Drawer(
                  child: SidebarWidget(isDrawer: true),
                )
              : null,
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    const HeaderWidget(),
                    Expanded(
                      child: Row(
                        children: [
                          if (!isMobile) const SidebarWidget(isDrawer: false),
                          Expanded(
                            child: Container(
                              color: provider.isDarkMode
                                  ? const Color(0xFF0F172A)
                                  : const Color(0xFFF8FAFC),
                              child: _resolveActiveView(provider),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Floating Toast Notification
                if (toast != null)
                  Positioned(
                    bottom: 24,
                    right: 24,
                    left: isMobile ? 24 : null,
                    child: AnimatedOpacity(
                      opacity: 1.0,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: toast.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(toast.icon, color: Colors.white, size: 18),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                toast.message,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _resolveActiveView(PassportProvider provider) {
    final role = provider.currentRole;
    final view = provider.activeView;

    // Student Views
    if (role == UserRole.student) {
      switch (view) {
        case 'browse-skills':
          return const BrowseSkills();
        case 'upload-evidence':
          return const EvidenceUploadWizard();
        case 'my-evidence':
          return const MyEvidenceHistory();
        case 'growth-timeline':
          return const SkillGrowthTimeline();
        case 'portfolio-preview':
          return const MyPortfolioPreview();
        case 'portfolio-privacy':
          return const PortfolioPrivacySettings();
        case 'academic-profile':
          return const StudentAcademicProfile();
        default:
          return const StudentDashboard();
      }
    }

    // Verifier Views
    if (role == UserRole.verifier) {
      switch (view) {
        case 'verification-queue':
          return const VerificationQueue();
        case 'evidence-review':
          return const EvidenceReviewWorkspace();
        case 'rubric-management':
          return const RubricManagement();
        case 'verification-history':
          return const VerificationHistory();
        case 'job-roles':
          return const JobRoleRequirements();
        default:
          return const VerifierDashboard();
      }
    }

    // Recruiter Views
    if (role == UserRole.recruiter) {
      switch (view) {
        case 'candidate-search':
          return const CandidateSearch();
        case 'candidate-comparison':
          return const CandidateComparisonView();
        case 'shortlist':
          return const ShortlistedCandidates();
        default:
          return const RecruiterDashboard();
      }
    }

    // Admin Views
    if (role == UserRole.admin) {
      switch (view) {
        case 'taxonomy-management':
          return const SkillTaxonomyManagement();
        case 'job-role-management':
          return const JobRoleManagement();
        case 'user-management':
          return const UserManagement();
        case 'audit-log':
          return const AuditLogViewer();
        case 'telemetry':
          return const SystemTelemetryDashboard();
        default:
          return const AdminOverview();
      }
    }

    return const StudentDashboard();
  }
}
