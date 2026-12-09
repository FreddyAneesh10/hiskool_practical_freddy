import '../entities/student.dart';
import '../repositories/attendance_repository.dart';

class UpdateAttendance {
  final AttendanceRepository _repository;

  const UpdateAttendance(this._repository);

  List<Student> call(String studentId) =>
      _repository.toggleAttendance(studentId);
}
