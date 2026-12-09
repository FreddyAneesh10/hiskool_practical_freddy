import '../entities/student.dart';

abstract class AttendanceRepository {
  List<Student> getStudents();

  List<Student> toggleAttendance(String studentId);

  Future<void> saveAttendance(List<Student> students);

  Future<List<Student>> getSavedAttendance();
}
