import '../entities/student.dart';
import '../repositories/attendance_repository.dart';

class GetSavedAttendance {
  final AttendanceRepository _repository;

  const GetSavedAttendance(this._repository);

  Future<List<Student>> call() => _repository.getSavedAttendance();
}
