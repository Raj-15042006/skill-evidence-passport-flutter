import 'issuer_model.dart';

enum EvidenceType {
  repository,
  document,
  projectUrl,
  certificate,
  videoDemo,
  codeSnippet;

  String get displayName {
    switch (this) {
      case EvidenceType.repository:
        return 'Code Repository';
      case EvidenceType.document:
        return 'Technical Document / PDF';
      case EvidenceType.projectUrl:
        return 'Live Project Deployment';
      case EvidenceType.certificate:
        return 'Accredited Certificate';
      case EvidenceType.videoDemo:
        return 'Video Walkthrough / Demo';
      case EvidenceType.codeSnippet:
        return 'Gist / Code Snippet';
    }
  }

  static EvidenceType fromString(String val) {
    switch (val.toUpperCase()) {
      case 'REPOSITORY':
        return EvidenceType.repository;
      case 'DOCUMENT':
        return EvidenceType.document;
      case 'PROJECT_URL':
        return EvidenceType.projectUrl;
      case 'CERTIFICATE':
        return EvidenceType.certificate;
      case 'VIDEO_DEMO':
        return EvidenceType.videoDemo;
      case 'CODE_SNIPPET':
        return EvidenceType.codeSnippet;
      default:
        return EvidenceType.repository;
    }
  }

  String toJson() {
    switch (this) {
      case EvidenceType.repository:
        return 'REPOSITORY';
      case EvidenceType.document:
        return 'DOCUMENT';
      case EvidenceType.projectUrl:
        return 'PROJECT_URL';
      case EvidenceType.certificate:
        return 'CERTIFICATE';
      case EvidenceType.videoDemo:
        return 'VIDEO_DEMO';
      case EvidenceType.codeSnippet:
        return 'CODE_SNIPPET';
    }
  }
}

enum EvidenceStatus {
  submitted,
  aiScreened,
  inReview,
  approved,
  rejected,
  needsInfo;

  String get displayName {
    switch (this) {
      case EvidenceStatus.submitted:
        return 'Submitted';
      case EvidenceStatus.aiScreened:
        return 'AI Pre-Screened';
      case EvidenceStatus.inReview:
        return 'In Review';
      case EvidenceStatus.approved:
        return 'Verified & Approved';
      case EvidenceStatus.rejected:
        return 'Rejected';
      case EvidenceStatus.needsInfo:
        return 'Needs Info';
    }
  }

  static EvidenceStatus fromString(String val) {
    switch (val.toUpperCase()) {
      case 'SUBMITTED':
        return EvidenceStatus.submitted;
      case 'AI_SCREENED':
        return EvidenceStatus.aiScreened;
      case 'IN_REVIEW':
        return EvidenceStatus.inReview;
      case 'APPROVED':
        return EvidenceStatus.approved;
      case 'REJECTED':
        return EvidenceStatus.rejected;
      case 'NEEDS_INFO':
        return EvidenceStatus.needsInfo;
      default:
        return EvidenceStatus.submitted;
    }
  }

  String toJson() {
    switch (this) {
      case EvidenceStatus.submitted:
        return 'SUBMITTED';
      case EvidenceStatus.aiScreened:
        return 'AI_SCREENED';
      case EvidenceStatus.inReview:
        return 'IN_REVIEW';
      case EvidenceStatus.approved:
        return 'APPROVED';
      case EvidenceStatus.rejected:
        return 'REJECTED';
      case EvidenceStatus.needsInfo:
        return 'NEEDS_INFO';
    }
  }
}

enum ProficiencyLevel {
  novice,
  intermediate,
  advanced,
  expert;

  String get displayName {
    switch (this) {
      case ProficiencyLevel.novice:
        return 'Novice';
      case ProficiencyLevel.intermediate:
        return 'Intermediate';
      case ProficiencyLevel.advanced:
        return 'Advanced';
      case ProficiencyLevel.expert:
        return 'Expert';
    }
  }

  static ProficiencyLevel fromString(String val) {
    switch (val.toLowerCase()) {
      case 'novice':
        return ProficiencyLevel.novice;
      case 'intermediate':
        return ProficiencyLevel.intermediate;
      case 'advanced':
        return ProficiencyLevel.advanced;
      case 'expert':
        return ProficiencyLevel.expert;
      default:
        return ProficiencyLevel.intermediate;
    }
  }

  String toJson() => displayName;
}

class AIScoreResult {
  final double confidenceScore;
  final ProficiencyLevel suggestedLevel;
  final bool similarityFlag;
  final Map<String, int> rubricSuggestions;
  final String summary;
  final String? modelVersion;
  final String? executionSource;

  const AIScoreResult({
    required this.confidenceScore,
    required this.suggestedLevel,
    required this.similarityFlag,
    required this.rubricSuggestions,
    required this.summary,
    this.modelVersion,
    this.executionSource,
  });

  Map<String, dynamic> toJson() {
    return {
      'confidenceScore': confidenceScore,
      'suggestedLevel': suggestedLevel.toJson(),
      'similarityFlag': similarityFlag,
      'rubricSuggestions': rubricSuggestions,
      'summary': summary,
      'modelVersion': modelVersion,
      'executionSource': executionSource,
    };
  }

  factory AIScoreResult.fromJson(Map<String, dynamic> json) {
    return AIScoreResult(
      confidenceScore: (json['confidenceScore'] as num?)?.toDouble() ?? 0.85,
      suggestedLevel: ProficiencyLevel.fromString(json['suggestedLevel'] as String? ?? 'Intermediate'),
      similarityFlag: json['similarityFlag'] as bool? ?? false,
      rubricSuggestions: (json['rubricSuggestions'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toInt()),
          ) ??
          {},
      summary: json['summary'] as String? ?? '',
      modelVersion: json['modelVersion'] as String?,
      executionSource: json['executionSource'] as String?,
    );
  }
}

class VerificationDecision {
  final String id;
  final String evidenceId;
  final String verifierId;
  final String verifierName;
  final String verifierAvatar;
  final String decision;
  final ProficiencyLevel proficiencyLevel;
  final Map<String, int> rubricScores;
  final int totalScore;
  final String comments;
  final String decidedAt;
  final bool? overrodeAISuggestion;
  final String? overrideReason;

  const VerificationDecision({
    required this.id,
    required this.evidenceId,
    required this.verifierId,
    required this.verifierName,
    required this.verifierAvatar,
    required this.decision,
    required this.proficiencyLevel,
    required this.rubricScores,
    required this.totalScore,
    required this.comments,
    required this.decidedAt,
    this.overrodeAISuggestion,
    this.overrideReason,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'evidenceId': evidenceId,
      'verifierId': verifierId,
      'verifierName': verifierName,
      'verifierAvatar': verifierAvatar,
      'decision': decision,
      'proficiencyLevel': proficiencyLevel.toJson(),
      'rubricScores': rubricScores,
      'totalScore': totalScore,
      'comments': comments,
      'decidedAt': decidedAt,
      if (overrodeAISuggestion != null) 'overrodeAISuggestion': overrodeAISuggestion,
      if (overrideReason != null) 'overrideReason': overrideReason,
    };
  }

  factory VerificationDecision.fromJson(Map<String, dynamic> json) {
    return VerificationDecision(
      id: json['id'] as String? ?? '',
      evidenceId: json['evidenceId'] as String? ?? '',
      verifierId: json['verifierId'] as String? ?? '',
      verifierName: json['verifierName'] as String? ?? 'Faculty Verifier',
      verifierAvatar: json['verifierAvatar'] as String? ?? '',
      decision: json['decision'] as String? ?? 'APPROVE',
      proficiencyLevel: ProficiencyLevel.fromString(json['proficiencyLevel'] as String? ?? 'Advanced'),
      rubricScores: (json['rubricScores'] as Map<String, dynamic>?)?.map(
            (k, v) => MapEntry(k, (v as num).toInt()),
          ) ??
          {},
      totalScore: (json['totalScore'] as num?)?.toInt() ?? 90,
      comments: json['comments'] as String? ?? '',
      decidedAt: json['decidedAt'] as String? ?? '',
      overrodeAISuggestion: json['overrodeAISuggestion'] as bool?,
      overrideReason: json['overrideReason'] as String?,
    );
  }
}

class Evidence {
  final String id;
  final String userId;
  final String studentName;
  final String studentAvatar;
  final String studentEmail;
  final String department;
  final String skillId;
  final String skillName;
  final String skillCategory;
  final EvidenceType type;
  final String title;
  final String description;
  final String fileRef;
  final String? externalUrl;
  final EvidenceStatus status;
  final String submittedAt;
  final String updatedAt;
  final String contentHash;
  final AIScoreResult? aiScore;
  final VerificationDecision? verification;
  final String? needsInfoComment;
  final CertificateIssuerInfo? issuerInfo;

  const Evidence({
    required this.id,
    required this.userId,
    required this.studentName,
    required this.studentAvatar,
    required this.studentEmail,
    required this.department,
    required this.skillId,
    required this.skillName,
    required this.skillCategory,
    required this.type,
    required this.title,
    required this.description,
    required this.fileRef,
    this.externalUrl,
    required this.status,
    required this.submittedAt,
    required this.updatedAt,
    required this.contentHash,
    this.aiScore,
    this.verification,
    this.needsInfoComment,
    this.issuerInfo,
  });

  Evidence copyWith({
    String? id,
    String? userId,
    String? studentName,
    String? studentAvatar,
    String? studentEmail,
    String? department,
    String? skillId,
    String? skillName,
    String? skillCategory,
    EvidenceType? type,
    String? title,
    String? description,
    String? fileRef,
    String? externalUrl,
    EvidenceStatus? status,
    String? submittedAt,
    String? updatedAt,
    String? contentHash,
    AIScoreResult? aiScore,
    VerificationDecision? verification,
    String? needsInfoComment,
    CertificateIssuerInfo? issuerInfo,
  }) {
    return Evidence(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      studentName: studentName ?? this.studentName,
      studentAvatar: studentAvatar ?? this.studentAvatar,
      studentEmail: studentEmail ?? this.studentEmail,
      department: department ?? this.department,
      skillId: skillId ?? this.skillId,
      skillName: skillName ?? this.skillName,
      skillCategory: skillCategory ?? this.skillCategory,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      fileRef: fileRef ?? this.fileRef,
      externalUrl: externalUrl ?? this.externalUrl,
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      contentHash: contentHash ?? this.contentHash,
      aiScore: aiScore ?? this.aiScore,
      verification: verification ?? this.verification,
      needsInfoComment: needsInfoComment ?? this.needsInfoComment,
      issuerInfo: issuerInfo ?? this.issuerInfo,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'studentName': studentName,
      'studentAvatar': studentAvatar,
      'studentEmail': studentEmail,
      'department': department,
      'skillId': skillId,
      'skillName': skillName,
      'skillCategory': skillCategory,
      'type': type.toJson(),
      'title': title,
      'description': description,
      'fileRef': fileRef,
      'externalUrl': externalUrl,
      'status': status.toJson(),
      'submittedAt': submittedAt,
      'updatedAt': updatedAt,
      'contentHash': contentHash,
      'aiScore': aiScore?.toJson(),
      'verification': verification?.toJson(),
      'needsInfoComment': needsInfoComment,
      'issuerInfo': issuerInfo?.toJson(),
    };
  }

  factory Evidence.fromJson(Map<String, dynamic> json) {
    return Evidence(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      studentName: json['studentName'] as String? ?? '',
      studentAvatar: json['studentAvatar'] as String? ?? '',
      studentEmail: json['studentEmail'] as String? ?? '',
      department: json['department'] as String? ?? '',
      skillId: json['skillId'] as String? ?? '',
      skillName: json['skillName'] as String? ?? '',
      skillCategory: json['skillCategory'] as String? ?? '',
      type: EvidenceType.fromString(json['type'] as String? ?? 'REPOSITORY'),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      fileRef: json['fileRef'] as String? ?? '',
      externalUrl: json['externalUrl'] as String?,
      status: EvidenceStatus.fromString(json['status'] as String? ?? 'SUBMITTED'),
      submittedAt: json['submittedAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
      contentHash: json['contentHash'] as String? ?? '',
      aiScore: json['aiScore'] != null
          ? AIScoreResult.fromJson(json['aiScore'] as Map<String, dynamic>)
          : null,
      verification: json['verification'] != null
          ? VerificationDecision.fromJson(json['verification'] as Map<String, dynamic>)
          : null,
      needsInfoComment: json['needsInfoComment'] as String?,
      issuerInfo: json['issuerInfo'] != null
          ? CertificateIssuerInfo.fromJson(json['issuerInfo'] as Map<String, dynamic>)
          : null,
    );
  }
}
