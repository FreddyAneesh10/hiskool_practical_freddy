import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/auth/role_provider.dart';
import 'core/di/injection.dart';
import 'core/routing/app_router.dart';
import 'features/attendance/presentation/providers/attendance_provider.dart';
import 'features/notices/presentation/providers/notice_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SchoolAttendanceApp());
}

class SchoolAttendanceApp extends StatefulWidget {
  final AttendanceProvider? attendanceProvider;
  final NoticeProvider? noticeProvider;
  final RoleProvider? roleProvider;

  const SchoolAttendanceApp({
    super.key,
    this.attendanceProvider,
    this.noticeProvider,
    this.roleProvider,
  });

  @override
  State<SchoolAttendanceApp> createState() => _SchoolAttendanceAppState();
}

class _SchoolAttendanceAppState extends State<SchoolAttendanceApp> {
  late final RoleProvider _roleProvider;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _roleProvider = widget.roleProvider ?? Injection.createRoleProvider();
    _router = AppRouter(roleProvider: _roleProvider).router;
  }

  @override
  void dispose() {
    _router.dispose();
    if (widget.roleProvider == null) {
      _roleProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<RoleProvider>.value(value: _roleProvider),
        ChangeNotifierProvider<AttendanceProvider>(
          create: (_) =>
              widget.attendanceProvider ?? Injection.createAttendanceProvider(),
        ),
        ChangeNotifierProvider<NoticeProvider>(
          create: (_) =>
              widget.noticeProvider ?? Injection.createNoticeProvider(),
        ),
      ],
      child: MaterialApp.router(
        title: 'HiSkool Attendance',
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E3A8A),
            brightness: Brightness.light,
          ),
        ),
      ),
    );
  }
}
