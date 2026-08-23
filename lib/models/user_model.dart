enum UserRole {
  student,
  verifier,
  recruiter,
  admin;

  String get displayName {
    switch (this) {
      case UserRole.student:
        return 'Student';
      case UserRole.verifier:
        return 'Faculty Verifier';
      case UserRole.recruiter:
        return 'Recruiter / Industry';
      case UserRole.admin:
        return 'Administrator';
    }
  }

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'student':
        return UserRole.student;
      case 'verifier':
        return UserRole.verifier;
      case 'recruiter':
        return UserRole.recruiter;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.student;
    }
  }

  String toJson() => name;
}

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String avatarUrl;
  final String? department;
  final int? graduationYear;
  final String? bio;
  final String? institution;
  final String? title;

  // Student specific academic fields
  final String? rollNumber;
  final String? degree;
  final int? currentSemester;
  final double? cgpa;
  final String? collegeState;
  final String? collegeCity;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.avatarUrl,
    this.department,
    this.graduationYear,
    this.bio,
    this.institution,
    this.title,
    this.rollNumber,
    this.degree,
    this.currentSemester,
    this.cgpa,
    this.collegeState,
    this.collegeCity,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? avatarUrl,
    String? department,
    int? graduationYear,
    String? bio,
    String? institution,
    String? title,
    String? rollNumber,
    String? degree,
    int? currentSemester,
    double? cgpa,
    String? collegeState,
    String? collegeCity,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      department: department ?? this.department,
      graduationYear: graduationYear ?? this.graduationYear,
      bio: bio ?? this.bio,
      institution: institution ?? this.institution,
      title: title ?? this.title,
      rollNumber: rollNumber ?? this.rollNumber,
      degree: degree ?? this.degree,
      currentSemester: currentSemester ?? this.currentSemester,
      cgpa: cgpa ?? this.cgpa,
      collegeState: collegeState ?? this.collegeState,
      collegeCity: collegeCity ?? this.collegeCity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.toJson(),
      'avatarUrl': avatarUrl,
      'department': department,
      'graduationYear': graduationYear,
      'bio': bio,
      'institution': institution,
      'title': title,
      'rollNumber': rollNumber,
      'degree': degree,
      'currentSemester': currentSemester,
      'cgpa': cgpa,
      'collegeState': collegeState,
      'collegeCity': collegeCity,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: UserRole.fromString(json['role'] as String),
      avatarUrl: json['avatarUrl'] as String? ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
      department: json['department'] as String?,
      graduationYear: json['graduationYear'] as int?,
      bio: json['bio'] as String?,
      institution: json['institution'] as String?,
      title: json['title'] as String?,
      rollNumber: json['rollNumber'] as String?,
      degree: json['degree'] as String?,
      currentSemester: json['currentSemester'] as int?,
      cgpa: (json['cgpa'] as num?)?.toDouble(),
      collegeState: json['collegeState'] as String?,
      collegeCity: json['collegeCity'] as String?,
    );
  }
}
