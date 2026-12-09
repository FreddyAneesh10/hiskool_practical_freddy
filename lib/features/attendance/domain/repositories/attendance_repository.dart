import '../entities/student.dart';

/// Contract for accessing, persisting, and updating student attendance data.
abstract class AttendanceRepository {
  /// Returns the full list of students.
  List<Student> getStudents();

  /// Toggles the attendance status for the student with [studentId]
  /// and returns the updated list of students.
  List<Student> toggleAttendance(String studentId);

  /// Persists the complete [students] attendance list locally.
  Future<void> saveAttendance(List<Student> students);

  /// Retrieves previously saved attendance, or falls back to the default
  /// student list if none exists or saved data is corrupted.
  Future<List<Student>> getSavedAttendance();
}
