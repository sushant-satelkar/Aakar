enum UserRole {
  child,
  parent,
  teacher,
  therapist,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.child:
        return 'Child';
      case UserRole.parent:
        return 'Parent';
      case UserRole.teacher:
        return 'Teacher';
      case UserRole.therapist:
        return 'Therapist';
    }
  }

  String get emoji {
    switch (this) {
      case UserRole.child:
        return '🧒';
      case UserRole.parent:
        return '👨‍👩‍👧';
      case UserRole.teacher:
        return '👩‍🏫';
      case UserRole.therapist:
        return '🩺';
    }
  }

  String get description {
    switch (this) {
      case UserRole.child:
        return 'Learn about emotions and play games';
      case UserRole.parent:
        return 'Supporting child at home';
      case UserRole.teacher:
        return 'Supporting child in classroom';
      case UserRole.therapist:
        return 'Professional therapeutic care';
    }
  }

  /// Returns the dashboard route for this role
  String get dashboardRoute {
    switch (this) {
      case UserRole.child:
        return '/child-dashboard';
      case UserRole.parent:
        return '/parent-dashboard';
      case UserRole.teacher:
        return '/teacher-dashboard';
      case UserRole.therapist:
        return '/therapist-dashboard';
    }
  }

  static UserRole fromString(String value) {
    switch (value) {
      case 'child':
        return UserRole.child;
      case 'parent':
        return UserRole.parent;
      case 'teacher':
        return UserRole.teacher;
      case 'therapist':
        return UserRole.therapist;
      default:
        throw ArgumentError('Unknown role: $value');
    }
  }
}
