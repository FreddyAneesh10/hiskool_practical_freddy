import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/attendance/data/datasources/student_local_datasource.dart';
import '../../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../../features/attendance/domain/repositories/attendance_repository.dart';
import '../../features/attendance/domain/usecases/get_saved_attendance.dart';
import '../../features/attendance/domain/usecases/get_students.dart';
import '../../features/attendance/domain/usecases/save_attendance.dart';
import '../../features/attendance/domain/usecases/search_students.dart';
import '../../features/attendance/domain/usecases/update_attendance.dart';
import '../../features/attendance/presentation/providers/attendance_provider.dart';
import '../../features/notices/data/datasources/notice_remote_datasource.dart';
import '../../features/notices/data/repositories/notice_repository_impl.dart';
import '../../features/notices/domain/repositories/notice_repository.dart';
import '../../features/notices/domain/usecases/get_notices.dart';
import '../../features/notices/presentation/providers/notice_provider.dart';
import '../auth/role_provider.dart';

/// Manual dependency injection container for the application.
class Injection {
  Injection._();

  static AttendanceProvider createAttendanceProvider({
    Future<SharedPreferences> Function()? prefsProvider,
    bool autoLoadSaved = true,
  }) {
    final StudentLocalDataSource localDataSource = StudentLocalDataSourceImpl(
      prefsProvider: prefsProvider,
    );
    final AttendanceRepository repository = AttendanceRepositoryImpl(
      localDataSource,
    );

    final provider = AttendanceProvider(
      getStudents: GetStudents(repository),
      updateAttendance: UpdateAttendance(repository),
      searchStudents: const SearchStudents(),
      saveAttendance: SaveAttendance(repository),
      getSavedAttendance: GetSavedAttendance(repository),
    )..loadStudents();

    if (autoLoadSaved) {
      provider.loadSavedAttendance();
    }

    return provider;
  }

  static NoticeProvider createNoticeProvider({http.Client? httpClient}) {
    final NoticeRemoteDataSource remoteDataSource = NoticeRemoteDataSourceImpl(
      client: httpClient,
    );
    final NoticeRepository repository = NoticeRepositoryImpl(remoteDataSource);

    return NoticeProvider(getNotices: GetNotices(repository));
  }

  static RoleProvider createRoleProvider() => RoleProvider();
}
