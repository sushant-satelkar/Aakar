/// User model for the AAKAR authentication system
class UserModel {
  final int? id;
  final String fullName;
  final String email;
  final String passwordHash;
  final String role; // 'child' | 'parent' | 'teacher' | 'therapist'
  final DateTime createdAt;
  final bool isVerified;

  const UserModel({
    this.id,
    required this.fullName,
    required this.email,
    required this.passwordHash,
    required this.role,
    required this.createdAt,
    this.isVerified = false,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String,
      role: map['role'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      isVerified: (map['is_verified'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'full_name': fullName,
      'email': email,
      'password_hash': passwordHash,
      'role': role,
      'created_at': createdAt.toIso8601String(),
      'is_verified': isVerified ? 1 : 0,
    };
  }

  /// Returns the route path for this user's dashboard
  String get dashboardRoute {
    switch (role) {
      case 'child':
        return '/child-dashboard';
      case 'parent':
        return '/parent-dashboard';
      case 'teacher':
        return '/teacher-dashboard';
      case 'therapist':
        return '/therapist-dashboard';
      default:
        return '/';
    }
  }

  /// Display label for the role
  String get roleDisplayName {
    switch (role) {
      case 'child':
        return 'Child';
      case 'parent':
        return 'Parent';
      case 'teacher':
        return 'Teacher';
      case 'therapist':
        return 'Therapist';
      default:
        return role;
    }
  }
}
