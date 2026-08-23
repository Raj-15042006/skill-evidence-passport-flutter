import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/skill_model.dart';
import '../models/evidence_model.dart';
import '../models/job_role_model.dart';
import '../models/audit_model.dart';
import '../models/telemetry_model.dart';
import '../models/portfolio_settings_model.dart';
import '../models/issuer_model.dart';
import '../models/education_stream_model.dart';
import '../services/mock_data.dart';
import '../services/ai_engine.dart';
import '../services/audit_engine.dart';
import '../services/document_verifier.dart';
import '../services/education_streams_data.dart';
import '../services/supabase_service.dart';

class ToastNotification {
  final String message;
  final Color backgroundColor;
  final IconData icon;

  const ToastNotification({
    required this.message,
    required this.backgroundColor,
    required this.icon,
  });
}

class PassportProvider extends ChangeNotifier {
  // Authentication & Persona State
  bool _isAuthenticated = false;
  UserRole _currentRole = UserRole.student;
  String _currentUserId = 'usr-student-1';
  bool _isDarkMode = true;

  // Navigation State
  String _activeView = 'dashboard';
  bool _sidebarCollapsed = false;

  // Selected Stream & Prefilled Project State
  String _selectedStreamCode = 'BTech-CSE';
  Map<String, String>? _prefilledProjectData;

  // Core Data Collections
  List<User> _users = List.from(initialUsers);
  List<Skill> _skills = List.from(initialSkills);
  List<Evidence> _evidences = List.from(initialEvidences);
  List<JobRole> _jobRoles = List.from(initialJobRoles);
  PortfolioSettings _portfolioSettings = initialPortfolioSettings;
  TelemetryMetrics _telemetry = initialTelemetry;
  final Set<String> _shortlistedCandidateIds = {'usr-student-1'};

  // Audit Ledger Engine
  late final AuditLedger _auditLedger;

  // Supabase REST Service
  late final SupabaseService _supabaseService;

  // Selected Evidence for Review workspace
  String? _selectedReviewEvidenceId;

  // Toast Notification
  ToastNotification? _toast;

  PassportProvider() {
    _auditLedger = AuditLedger();
    _supabaseService = SupabaseService();
    _initSupabaseSync();
  }

  Future<void> _initSupabaseSync() async {
    try {
      final sbUsers = await _supabaseService.fetchUsers();
      final sbSkills = await _supabaseService.fetchSkills();
      if (sbUsers.isNotEmpty) _users = sbUsers;
      if (sbSkills.isNotEmpty) _skills = sbSkills;
      notifyListeners();
    } catch (_) {}
  }

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  UserRole get currentRole => _currentRole;
  String get currentUserId => _currentUserId;
  bool get isDarkMode => _isDarkMode;
  String get activeView => _activeView;
  bool get sidebarCollapsed => _sidebarCollapsed;
  String get selectedStreamCode => _selectedStreamCode;
  Map<String, String>? get prefilledProjectData => _prefilledProjectData;
  List<User> get users => List.unmodifiable(_users);
  List<Skill> get skills => List.unmodifiable(_skills);
  List<Evidence> get evidences => List.unmodifiable(_evidences);
  List<JobRole> get jobRoles => List.unmodifiable(_jobRoles);
  PortfolioSettings get portfolioSettings => _portfolioSettings;
  TelemetryMetrics get telemetry => _telemetry;
  Set<String> get shortlistedCandidateIds => Set.unmodifiable(_shortlistedCandidateIds);
  List<AuditLog> get auditLogs => _auditLedger.getLogs();
  String? get selectedReviewEvidenceId => _selectedReviewEvidenceId;
  ToastNotification? get toast => _toast;

  User get currentUser {
    return _users.firstWhere(
      (u) => u.id == _currentUserId,
      orElse: () => _users.first,
    );
  }

  List<Skill> getSkillsForStream(String streamCode) {
    return EducationStreamsData.getSkillsForStream(streamCode, _skills);
  }

  List<ProjectShowcase> getProjectsForStream(String streamCode) {
    return EducationStreamsData.getProjectsForStream(streamCode);
  }

  // --- ACTIONS ---

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void toggleSidebar() {
    _sidebarCollapsed = !_sidebarCollapsed;
    notifyListeners();
  }

  void setActiveView(String view) {
    _activeView = view;
    notifyListeners();
  }

  void setSelectedStreamCode(String code) {
    _selectedStreamCode = code;
    notifyListeners();
  }

  void setPrefilledProjectData(Map<String, String>? data) {
    _prefilledProjectData = data;
    notifyListeners();
  }

  void setSelectedReviewEvidenceId(String? id) {
    _selectedReviewEvidenceId = id;
    notifyListeners();
  }

  void showToast(String message, {Color backgroundColor = const Color(0xFF1E3A5F), IconData icon = Icons.info_outline}) {
    _toast = ToastNotification(message: message, backgroundColor: backgroundColor, icon: icon);
    notifyListeners();
    Future.delayed(const Duration(seconds: 4), () {
      _toast = null;
      notifyListeners();
    });
  }

  void dismissToast() {
    _toast = null;
    notifyListeners();
  }

  // Auth Operations
  void login(String userId) {
    _currentUserId = userId;
    final user = currentUser;
    _currentRole = user.role;
    _isAuthenticated = true;
    _activeView = 'dashboard';
    showToast('Logged in as ${user.name} (${user.role.displayName})', backgroundColor: const Color(0xFF15803D), icon: Icons.login);
    notifyListeners();
  }

  void switchRole(UserRole role) {
    _currentRole = role;
    final candidate = _users.firstWhere(
      (u) => u.role == role,
      orElse: () => currentUser,
    );
    _currentUserId = candidate.id;
    _activeView = 'dashboard';
    showToast('Switched to ${role.displayName} persona (${candidate.name})', backgroundColor: const Color(0xFF2D5F8A), icon: Icons.switch_account);
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    _currentRole = UserRole.student;
    _activeView = 'dashboard';
    showToast('Successfully logged out', backgroundColor: const Color(0xFF5A738A), icon: Icons.logout);
    notifyListeners();
  }

  void updateUserProfile(User updatedUser) {
    _users = _users.map((u) => u.id == updatedUser.id ? updatedUser : u).toList();
    showToast('Profile updated successfully', backgroundColor: const Color(0xFF15803D), icon: Icons.check_circle);
    notifyListeners();
  }

  // Submit Evidence
  Future<Evidence> submitEvidence({
    required String skillId,
    required EvidenceType type,
    required String title,
    required String description,
    required String fileRef,
    String? externalUrl,
    CertificateIssuerInfo? issuerInfo,
  }) async {
    final skill = _skills.firstWhere((s) => s.id == skillId);
    final student = currentUser;
    final now = DateTime.now();

    // Generate SHA-256 Hash
    final contentHash = AuditLedger.hashPayload('$title$description$fileRef${student.id}');

    // Local AI Scoring Engine
    final aiResult = AiEngine.evaluateEvidence(
      title: title,
      description: description,
      fileRef: fileRef,
      skillName: skill.name,
      evidenceType: type.displayName,
      rubricCriteria: skill.rubricCriteria,
    );

    final newEvidence = Evidence(
      id: 'evid-${DateTime.now().millisecondsSinceEpoch}',
      userId: student.id,
      studentName: student.name,
      studentAvatar: student.avatarUrl,
      studentEmail: student.email,
      department: student.department ?? 'Computer Science',
      skillId: skill.id,
      skillName: skill.name,
      skillCategory: skill.category,
      type: type,
      title: title,
      description: description,
      fileRef: fileRef,
      externalUrl: externalUrl,
      status: EvidenceStatus.submitted,
      submittedAt: now,
      updatedAt: now,
      contentHash: contentHash,
      aiScore: aiResult,
      issuerInfo: issuerInfo,
    );

    _evidences = [newEvidence, ..._evidences];
    _telemetry = _telemetry.copyWith(
      totalSubmissions: _telemetry.totalSubmissions + 1,
      pendingQueueDepth: _telemetry.pendingQueueDepth + 1,
    );

    // Cryptographic Ledger Record
    _auditLedger.appendLog(
      actorId: student.id,
      actorName: student.name,
      actorRole: student.role,
      action: 'EVIDENCE_SUBMITTED',
      entityType: 'EVIDENCE',
      entityId: newEvidence.id,
      payloadSummary: 'Submitted ${newEvidence.title} for ${skill.name} (${type.displayName})',
    );

    // Sync to Supabase in background
    _supabaseService.saveEvidence(newEvidence);

    showToast('Evidence successfully registered on ledger!', backgroundColor: const Color(0xFF15803D), icon: Icons.cloud_done);
    notifyListeners();
    return newEvidence;
  }

  // Verification Decision
  void decideVerification({
    required String evidenceId,
    required String decision, // 'APPROVE' | 'REJECT' | 'REQUEST_INFO'
    required ProficiencyLevel proficiencyLevel,
    required Map<String, int> rubricScores,
    required String comments,
    String? overrideReason,
  }) {
    final verifier = currentUser;
    final now = DateTime.now();
    final totalScore = rubricScores.values.fold(0, (acc, s) => acc + s);

    final verificationDecision = VerificationDecision(
      id: 'ver-${DateTime.now().millisecondsSinceEpoch}',
      evidenceId: evidenceId,
      verifierId: verifier.id,
      verifierName: verifier.name,
      verifierAvatar: verifier.avatarUrl,
      decision: decision,
      proficiencyLevel: proficiencyLevel,
      rubricScores: rubricScores,
      totalScore: totalScore,
      comments: comments,
      decidedAt: now,
      overrodeAiSuggestion: overrideReason != null && overrideReason.isNotEmpty,
      overrideReason: overrideReason,
    );

    EvidenceStatus newStatus;
    if (decision == 'APPROVE') {
      newStatus = EvidenceStatus.approved;
    } else if (decision == 'REJECT') {
      newStatus = EvidenceStatus.rejected;
    } else {
      newStatus = EvidenceStatus.needsInfo;
    }

    _evidences = _evidences.map((ev) {
      if (ev.id == evidenceId) {
        return ev.copyWith(
          status: newStatus,
          updatedAt: now,
          verification: verificationDecision,
          needsInfoComment: decision == 'REQUEST_INFO' ? comments : null,
        );
      }
      return ev;
    }).toList();

    _telemetry = _telemetry.copyWith(
      pendingQueueDepth: (_telemetry.pendingQueueDepth > 0 ? _telemetry.pendingQueueDepth - 1 : 0),
      approvedCount: decision == 'APPROVE' ? _telemetry.approvedCount + 1 : _telemetry.approvedCount,
      rejectedCount: decision == 'REJECT' ? _telemetry.rejectedCount + 1 : _telemetry.rejectedCount,
      needsInfoCount: decision == 'REQUEST_INFO' ? _telemetry.needsInfoCount + 1 : _telemetry.needsInfoCount,
    );

    _auditLedger.appendLog(
      actorId: verifier.id,
      actorName: verifier.name,
      actorRole: verifier.role,
      action: 'VERIFICATION_DECIDED',
      entityType: 'EVIDENCE',
      entityId: evidenceId,
      payloadSummary: '$decision by ${verifier.name} ($proficiencyLevel) - Total score: $totalScore pts',
    );

    _supabaseService.saveVerification(verificationDecision);

    showToast('Decision recorded: $decision', backgroundColor: decision == 'APPROVE' ? const Color(0xFF15803D) : const Color(0xFF991B1B), icon: Icons.gavel);
    notifyListeners();
  }

  // Recruiter Shortlist
  void toggleShortlistCandidate(String candidateId) {
    if (_shortlistedCandidateIds.contains(candidateId)) {
      _shortlistedCandidateIds.remove(candidateId);
      showToast('Removed candidate from shortlist', backgroundColor: const Color(0xFF5A738A), icon: Icons.bookmark_remove);
    } else {
      _shortlistedCandidateIds.add(candidateId);
      showToast('Candidate shortlisted for interviews!', backgroundColor: const Color(0xFF1E3A5F), icon: Icons.bookmark_added);
    }
    notifyListeners();
  }

  // Portfolio Privacy
  void updatePortfolioPrivacy(VisibleFields updated) {
    _portfolioSettings = _portfolioSettings.copyWith(visibleFields: updated);
    showToast('Portfolio visibility settings saved', backgroundColor: const Color(0xFF15803D), icon: Icons.lock);
    notifyListeners();
  }

  void togglePublicPortfolio(bool isPublic) {
    _portfolioSettings = _portfolioSettings.copyWith(isPublic: isPublic);
    showToast(isPublic ? 'Public portfolio link enabled' : 'Portfolio is now private', backgroundColor: const Color(0xFF1E3A5F), icon: Icons.public);
    notifyListeners();
  }

  // Admin Skills Taxonomy
  void addSkillToTaxonomy(Skill newSkill) {
    _skills = [..._skills, newSkill];
    _auditLedger.appendLog(
      actorId: currentUser.id,
      actorName: currentUser.name,
      actorRole: currentUser.role,
      action: 'TAXONOMY_SKILL_ADDED',
      entityType: 'SKILL',
      entityId: newSkill.id,
      payloadSummary: 'Added skill ${newSkill.name} to taxonomy (${newSkill.category})',
    );
    showToast('Added ${newSkill.name} to Skill Taxonomy', backgroundColor: const Color(0xFF15803D), icon: Icons.add_circle);
    notifyListeners();
  }

  void updateSkillTaxonomy(String skillId, Skill updated) {
    _skills = _skills.map((s) => s.id == skillId ? updated : s).toList();
    notifyListeners();
  }

  void addJobRole(JobRole role) {
    _jobRoles = [..._jobRoles, role];
    showToast('Added job benchmark role: ${role.title}', backgroundColor: const Color(0xFF15803D), icon: Icons.work);
    notifyListeners();
  }

  // Cryptographic Ledger Verification
  IntegrityCheckResult verifyAuditLedgerIntegrity() {
    final result = _auditLedger.verifyIntegrity();
    _telemetry = _telemetry.copyWith(
      auditLedgerStatus: result.isValid ? AuditLedgerStatus.healthy : AuditLedgerStatus.tampered,
    );
    notifyListeners();
    return result;
  }

  void tamperAuditLedgerForDemo(int index) {
    _auditLedger.tamperLogForDemo(index);
    _telemetry = _telemetry.copyWith(auditLedgerStatus: AuditLedgerStatus.tampered);
    showToast('Tampered Block #$index for demo verification!', backgroundColor: const Color(0xFF991B1B), icon: Icons.warning_amber);
    notifyListeners();
  }
}
