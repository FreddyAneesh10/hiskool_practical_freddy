import '../entities/student.dart';

/// Contract for accessing and updating student attendance data.
abstract class AttendanceRepository {
  /// Returns the full list of students.
  List<Student> getStudents();

  /// Toggles the attendance status for the student with [studentId]
  /// and returns the updated list of students.
  List<Student> toggleAttendance(String studentId);
}
