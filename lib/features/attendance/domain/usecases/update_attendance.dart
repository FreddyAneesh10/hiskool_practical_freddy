import '../entities/student.dart';
import '../repositories/attendance_repository.dart';

/// Use case for toggling a student's attendance status.
class UpdateAttendance {
  final AttendanceRepository _repository;

  const UpdateAttendance(this._repository);

  List<Student> call(String studentId) =>
      _repository.toggleAttendance(studentId);
}
