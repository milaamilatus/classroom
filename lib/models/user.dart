class User {
  final String id;
  final String name;
  final String email;
  final List<String> completedLessons;
  final List<String> preferredSubjects;
  final int level; // 1-10

  User({
    required this.id,
    required this.name,
    required this.email,
    this.completedLessons = const [],
    this.preferredSubjects = const [],
    this.level = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'completedLessons': completedLessons,
      'preferredSubjects': preferredSubjects,
      'level': level,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['name'],
      email: json['email'],
      completedLessons: List<String>.from((json['completed_lessons'] ?? json['completedLessons'] ?? []).map((id) => id.toString())),
      preferredSubjects: List<String>.from(json['preferred_subjects'] ?? json['preferredSubjects'] ?? []),
      level: json['level'] ?? 1,
    );
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    List<String>? completedLessons,
    List<String>? preferredSubjects,
    int? level,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      completedLessons: completedLessons ?? this.completedLessons,
      preferredSubjects: preferredSubjects ?? this.preferredSubjects,
      level: level ?? this.level,
    );
  }
}