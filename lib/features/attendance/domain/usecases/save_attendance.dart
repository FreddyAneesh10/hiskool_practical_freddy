import '../entities/student.dart';
import '../repositories/attendance_repository.dart';

class SaveAttendance {
  final AttendanceRepository _repository;

  const SaveAttendance(this._repository);

  Future<void> call(List<Student> students) =>
      _repository.saveAttendance(students);
}
