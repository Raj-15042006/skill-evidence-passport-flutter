class ProjectShowcase {
  final String id;
  final String title;
  final String streamCode;
  final String streamName;
  final String category;
  final String description;
  final List<String> techStack;
  final String? githubUrl;
  final String? liveUrl;
  final List<String> suggestedSkillIds;
  final List<String>? suggestedSkillNames;
  final String difficulty; // 'Beginner' | 'Intermediate' | 'Advanced' | 'Capstone'
  final List<String> learningOutcomes;

  const ProjectShowcase({
    required this.id,
    required this.title,
    required this.streamCode,
    required this.streamName,
    required this.category,
    required this.description,
    required this.techStack,
    this.githubUrl,
    this.liveUrl,
    required this.suggestedSkillIds,
    this.suggestedSkillNames,
    required this.difficulty,
    required this.learningOutcomes,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'streamCode': streamCode,
      'streamName': streamName,
      'category': category,
      'description': description,
      'techStack': techStack,
      'githubUrl': githubUrl,
      'liveUrl': liveUrl,
      'suggestedSkillIds': suggestedSkillIds,
      'suggestedSkillNames': suggestedSkillNames,
      'difficulty': difficulty,
      'learningOutcomes': learningOutcomes,
    };
  }

  factory ProjectShowcase.fromJson(Map<String, dynamic> json) {
    return ProjectShowcase(
      id: json['id'] as String,
      title: json['title'] as String,
      streamCode: json['streamCode'] as String,
      streamName: json['streamName'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      techStack: (json['techStack'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      githubUrl: json['githubUrl'] as String?,
      liveUrl: json['liveUrl'] as String?,
      suggestedSkillIds: (json['suggestedSkillIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      suggestedSkillNames: (json['suggestedSkillNames'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      difficulty: json['difficulty'] as String? ?? 'Intermediate',
      learningOutcomes: (json['learningOutcomes'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class EducationStream {
  final String code;
  final String name;
  final String category;
  final String icon;
  final String description;
  final List<String> coreDomains;
  final List<String> recommendedSkillIds;
  final List<ProjectShowcase> curatedProjects;

  const EducationStream({
    required this.code,
    required this.name,
    required this.category,
    required this.icon,
    required this.description,
    required this.coreDomains,
    required this.recommendedSkillIds,
    required this.curatedProjects,
  });

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'category': category,
      'icon': icon,
      'description': description,
      'coreDomains': coreDomains,
      'recommendedSkillIds': recommendedSkillIds,
      'curatedProjects': curatedProjects.map((p) => p.toJson()).toList(),
    };
  }

  factory EducationStream.fromJson(Map<String, dynamic> json) {
    return EducationStream(
      code: json['code'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      icon: json['icon'] as String,
      description: json['description'] as String,
      coreDomains: (json['coreDomains'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      recommendedSkillIds: (json['recommendedSkillIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      curatedProjects: (json['curatedProjects'] as List<dynamic>?)
              ?.map((p) => ProjectShowcase.fromJson(p as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
