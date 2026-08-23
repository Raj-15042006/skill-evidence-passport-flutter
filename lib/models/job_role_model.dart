import 'evidence_model.dart';

class RequiredSkill {
  final String skillId;
  final String? skillName;
  final ProficiencyLevel minLevel;
  final double weight;

  const RequiredSkill({
    required this.skillId,
    this.skillName,
    required this.minLevel,
    required this.weight,
  });

  Map<String, dynamic> toJson() {
    return {
      'skillId': skillId,
      'skillName': skillName,
      'minLevel': minLevel.toJson(),
      'weight': weight,
    };
  }

  factory RequiredSkill.fromJson(Map<String, dynamic> json) {
    return RequiredSkill(
      skillId: json['skillId'] as String? ?? '',
      skillName: json['skillName'] as String?,
      minLevel: ProficiencyLevel.fromString(
        (json['minLevel'] ?? json['minimumLevel'] ?? 'Intermediate') as String,
      ),
      weight: (json['weight'] as num?)?.toDouble() ?? 0.25,
    );
  }
}

class JobRole {
  final String id;
  final String title;
  final String department;
  final String? description;
  final List<RequiredSkill> requiredSkills;

  const JobRole({
    required this.id,
    required this.title,
    required this.department,
    this.description,
    required this.requiredSkills,
  });

  JobRole copyWith({
    String? id,
    String? title,
    String? department,
    String? description,
    List<RequiredSkill>? requiredSkills,
  }) {
    return JobRole(
      id: id ?? this.id,
      title: title ?? this.title,
      department: department ?? this.department,
      description: description ?? this.description,
      requiredSkills: requiredSkills ?? this.requiredSkills,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'department': department,
      'description': description,
      'requiredSkills': requiredSkills.map((s) => s.toJson()).toList(),
    };
  }

  factory JobRole.fromJson(Map<String, dynamic> json) {
    return JobRole(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Engineering Role',
      department: json['department'] as String? ?? 'Engineering',
      description: json['description'] as String?,
      requiredSkills: (json['requiredSkills'] as List<dynamic>?)
              ?.map((s) => RequiredSkill.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
