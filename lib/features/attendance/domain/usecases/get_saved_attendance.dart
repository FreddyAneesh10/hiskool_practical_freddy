import '../entities/student.dart';
import '../repositories/attendance_repository.dart';

/// Use case for restoring saved student attendance from local storage.
class GetSavedAttendance {
  final AttendanceRepository _repository;

  const GetSavedAttendance(this._repository);

  Future<List<Student>> call() => _repository.getSavedAttendance();
}
