import '../entities/student.dart';
import '../repositories/attendance_repository.dart';

/// Use case for retrieving all students.
class GetStudents {
  final AttendanceRepository _repository;

  const GetStudents(this._repository);

  List<Student> call() => _repository.getStudents();
}
