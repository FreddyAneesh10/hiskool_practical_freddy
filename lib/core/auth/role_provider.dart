import 'package:flutter/foundation.dart';

/// Supported user roles for role-based navigation and access control.
enum UserRole {
  teacher,
  schoolAdmin,
}

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.teacher:
        return 'Teacher';
      case UserRole.schoolAdmin:
        return 'School Admin';
    }
  }
}

/// Manages the active [UserRole] and notifies listeners on role switches.
class RoleProvider extends ChangeNotifier {
  UserRole _currentRole = UserRole.teacher;

  UserRole get currentRole => _currentRole;

  bool get isAdmin => _currentRole == UserRole.schoolAdmin;

  void setRole(UserRole role) {
    if (_currentRole == role) return;
    _currentRole = role;
    notifyListeners();
  }
}
