class RubricCriterion {
  final String id;
  final String name;
  final int maxPoints;
  final String description;
  final double? weight;

  const RubricCriterion({
    required this.id,
    required this.name,
    required this.maxPoints,
    required this.description,
    this.weight,
  });

  RubricCriterion copyWith({
    String? id,
    String? name,
    int? maxPoints,
    String? description,
    double? weight,
  }) {
    return RubricCriterion(
      id: id ?? this.id,
      name: name ?? this.name,
      maxPoints: maxPoints ?? this.maxPoints,
      description: description ?? this.description,
      weight: weight ?? this.weight,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'maxPoints': maxPoints,
      'description': description,
      if (weight != null) 'weight': weight,
    };
  }

  factory RubricCriterion.fromJson(Map<String, dynamic> json) {
    return RubricCriterion(
      id: json['id'] as String,
      name: json['name'] as String,
      maxPoints: json['maxPoints'] as int? ?? 10,
      description: json['description'] as String? ?? '',
      weight: (json['weight'] as num?)?.toDouble(),
    );
  }
}

class Skill {
  final String id;
  final String name;
  final String category;
  final String? domain;
  final String? streamCode;
  final int taxonomyVersion;
  final String description;
  final String icon;
  final List<String>? keywords;
  final List<RubricCriterion> rubricCriteria;

  const Skill({
    required this.id,
    required this.name,
    required this.category,
    this.domain,
    this.streamCode,
    required this.taxonomyVersion,
    required this.description,
    required this.icon,
    this.keywords,
    required this.rubricCriteria,
  });

  Skill copyWith({
    String? id,
    String? name,
    String? category,
    String? domain,
    String? streamCode,
    int? taxonomyVersion,
    String? description,
    String? icon,
    List<String>? keywords,
    List<RubricCriterion>? rubricCriteria,
  }) {
    return Skill(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      domain: domain ?? this.domain,
      streamCode: streamCode ?? this.streamCode,
      taxonomyVersion: taxonomyVersion ?? this.taxonomyVersion,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      keywords: keywords ?? this.keywords,
      rubricCriteria: rubricCriteria ?? this.rubricCriteria,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      if (domain != null) 'domain': domain,
      if (streamCode != null) 'streamCode': streamCode,
      'taxonomyVersion': taxonomyVersion,
      'description': description,
      'icon': icon,
      'keywords': keywords,
      'rubricCriteria': rubricCriteria.map((c) => c.toJson()).toList(),
    };
  }

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      domain: json['domain'] as String?,
      streamCode: json['streamCode'] as String?,
      taxonomyVersion: json['taxonomyVersion'] as int? ?? 1,
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? 'code',
      keywords: (json['keywords'] as List<dynamic>?)?.map((k) => k.toString()).toList(),
      rubricCriteria: (json['rubricCriteria'] as List<dynamic>?)
              ?.map((c) => RubricCriterion.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
