import 'package:flutter/foundation.dart';

import '../../domain/entities/student.dart';
import '../../domain/usecases/get_students.dart';
import '../../domain/usecases/search_students.dart';
import '../../domain/usecases/update_attendance.dart';

/// State management provider for the Attendance feature.
class AttendanceProvider extends ChangeNotifier {
  final GetStudents _getStudents;
  final UpdateAttendance _updateAttendance;
  final SearchStudents _searchStudents;

  List<Student> _students = const [];
  String _searchQuery = '';

  AttendanceProvider({
    required GetStudents getStudents,
    required UpdateAttendance updateAttendance,
    required SearchStudents searchStudents,
  })  : _getStudents = getStudents,
        _updateAttendance = updateAttendance,
        _searchStudents = searchStudents;

  /// Current search query entered by the user.
  String get searchQuery => _searchQuery;

  /// Total number of students in the class (independent of search filter).
  int get totalStudents => _students.length;

  /// Number of students currently marked present (independent of search filter).
  int get presentCount => _students.where((student) => student.isPresent).length;

  /// Number of students currently marked absent (independent of search filter).
  int get absentCount => _students.where((student) => !student.isPresent).length;

  /// Students matching the current [searchQuery], preserving attendance status.
  List<Student> get filteredStudents =>
      _searchStudents(_students, _searchQuery);

  /// Loads the initial student list from the repository.
  void loadStudents() {
    _students = _getStudents();
    notifyListeners();
  }

  /// Toggles the attendance status of the student matching [studentId].
  void toggleAttendance(String studentId) {
    _students = _updateAttendance(studentId);
    notifyListeners();
  }

  /// Updates the active search query without modifying original student data.
  void searchStudents(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }
}
