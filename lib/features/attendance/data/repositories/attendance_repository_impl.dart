import '../../domain/entities/student.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/student_local_datasource.dart';
import '../models/student_model.dart';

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

  @override
  Future<void> saveAttendance(List<Student> students) {
    final models = students
        .map(StudentModel.fromEntity)
        .toList(growable: false);
    return _localDataSource.saveAttendance(models);
  }

  @override
  Future<List<Student>> getSavedAttendance() {
    return _localDataSource.getSavedAttendance();
  }
}
