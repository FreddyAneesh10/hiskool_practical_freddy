import '../../features/attendance/data/datasources/student_local_datasource.dart';
import '../../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../../features/attendance/domain/repositories/attendance_repository.dart';
import '../../features/attendance/domain/usecases/get_students.dart';
import '../../features/attendance/domain/usecases/search_students.dart';
import '../../features/attendance/domain/usecases/update_attendance.dart';
import '../../features/attendance/presentation/providers/attendance_provider.dart';

class Injection {
  Injection._();

  static AttendanceProvider createAttendanceProvider() {
    final StudentLocalDataSource localDataSource = StudentLocalDataSourceImpl();
    final AttendanceRepository repository = AttendanceRepositoryImpl(
      localDataSource,
    );

    final getStudents = GetStudents(repository);
    final updateAttendance = UpdateAttendance(repository);
    const searchStudents = SearchStudents();

    return AttendanceProvider(
      getStudents: getStudents,
      updateAttendance: updateAttendance,
      searchStudents: searchStudents,
    )..loadStudents();
  }
}
