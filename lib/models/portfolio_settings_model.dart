class VisibleFields {
  final bool showEmail;
  final bool showDepartment;
  final bool showGraduationYear;
  final bool showTimeline;

  const VisibleFields({
    required this.showEmail,
    required this.showDepartment,
    required this.showGraduationYear,
    required this.showTimeline,
  });

  VisibleFields copyWith({
    bool? showEmail,
    bool? showDepartment,
    bool? showGraduationYear,
    bool? showTimeline,
  }) {
    return VisibleFields(
      showEmail: showEmail ?? this.showEmail,
      showDepartment: showDepartment ?? this.showDepartment,
      showGraduationYear: showGraduationYear ?? this.showGraduationYear,
      showTimeline: showTimeline ?? this.showTimeline,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'showEmail': showEmail,
      'showDepartment': showDepartment,
      'showGraduationYear': showGraduationYear,
      'showTimeline': showTimeline,
    };
  }

  factory VisibleFields.fromJson(Map<String, dynamic> json) {
    return VisibleFields(
      showEmail: json['showEmail'] as bool? ?? true,
      showDepartment: json['showDepartment'] as bool? ?? true,
      showGraduationYear: json['showGraduationYear'] as bool? ?? true,
      showTimeline: json['showTimeline'] as bool? ?? true,
    );
  }
}

class PortfolioSettings {
  final String id;
  final String userId;
  final String shareableSlug;
  final bool isPublic;
  final VisibleFields visibleFields;

  const PortfolioSettings({
    required this.id,
    required this.userId,
    required this.shareableSlug,
    required this.isPublic,
    required this.visibleFields,
  });

  PortfolioSettings copyWith({
    String? id,
    String? userId,
    String? shareableSlug,
    bool? isPublic,
    VisibleFields? visibleFields,
  }) {
    return PortfolioSettings(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      shareableSlug: shareableSlug ?? this.shareableSlug,
      isPublic: isPublic ?? this.isPublic,
      visibleFields: visibleFields ?? this.visibleFields,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'shareableSlug': shareableSlug,
      'isPublic': isPublic,
      'visibleFields': visibleFields.toJson(),
    };
  }

  factory PortfolioSettings.fromJson(Map<String, dynamic> json) {
    return PortfolioSettings(
      id: json['id'] as String,
      userId: json['userId'] as String,
      shareableSlug: json['shareableSlug'] as String,
      isPublic: json['isPublic'] as bool? ?? true,
      visibleFields: VisibleFields.fromJson(
        json['visibleFields'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}
