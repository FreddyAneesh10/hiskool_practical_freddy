import '../../domain/entities/student.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/student_local_datasource.dart';

/// Concrete implementation of [AttendanceRepository] backed by
/// [StudentLocalDataSource].
class AttendanceRepositoryImpl implements AttendanceRepository {
  final StudentLocalDataSource _localDataSource;

  const AttendanceRepositoryImpl(this._localDataSource);

  @override
  List<Student> getStudents() {
    return _localDataSource.getStudents();
  }

  @override
  List<Student> toggleAttendance(String studentId) {
    return _localDataSource.toggleAttendance(studentId);
  }
}
