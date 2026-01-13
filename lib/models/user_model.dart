// FILE: lib/models/user_model.dart

class User {
  final String id;
  final String username;
  final String password;
  final String name;
  final int? grade;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.password,
    required this.name,
    this.grade,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      username: json['username'] as String,
      password: json['password'] as String,
      name: json['name'] as String,
      grade: json['grade'] as int?,
      role: json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'name': name,
      'grade': grade,
      'role': role,
    };
  }
}
