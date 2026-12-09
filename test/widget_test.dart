import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hiskool_practical_freddy/core/auth/role_provider.dart';
import 'package:hiskool_practical_freddy/core/di/injection.dart';
import 'package:hiskool_practical_freddy/features/attendance/data/datasources/student_local_datasource.dart';
import 'package:hiskool_practical_freddy/features/attendance/data/models/student_model.dart';
import 'package:hiskool_practical_freddy/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:hiskool_practical_freddy/features/fees_defaulters/presentation/screens/fees_defaulters_report_screen.dart';
import 'package:hiskool_practical_freddy/features/notices/data/models/notice_model.dart';
import 'package:hiskool_practical_freddy/features/notices/presentation/providers/notice_provider.dart';
import 'package:hiskool_practical_freddy/main.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  http.Client createSuccessNoticeClient() {
    return MockClient((request) async {
      final notices = List.generate(
        6,
        (index) => {
          'id': index + 1,
          'title': 'School Notice ${index + 1}',
          'body': 'Notice body content for item ${index + 1}.',
        },
      );
      return http.Response(jsonEncode(notices), 200);
    });
  }

  group('Task 1 & Task 2.2/2.3: AttendanceProvider unit tests', () {
    test(
      'loads at least 8 students all initially present with >=2 null phones',
      () {
        final provider = Injection.createAttendanceProvider(
          autoLoadSaved: false,
        );

        expect(provider.totalStudents, greaterThanOrEqualTo(8));
        expect(provider.presentCount, provider.totalStudents);
        expect(provider.absentCount, 0);

        final nullPhoneCount = provider.filteredStudents
            .where((student) => student.guardianPhone == null)
            .length;
        expect(nullPhoneCount, greaterThanOrEqualTo(2));
      },
    );

    test(
      'toggling attendance updates present and absent counts immediately',
      () {
        final provider = Injection.createAttendanceProvider(
          autoLoadSaved: false,
        );
        final firstStudentId = provider.filteredStudents.first.id;
        final total = provider.totalStudents;

        provider.toggleAttendance(firstStudentId);
        expect(provider.presentCount, total - 1);
        expect(provider.absentCount, 1);

        provider.toggleAttendance(firstStudentId);
        expect(provider.presentCount, total);
        expect(provider.absentCount, 0);
      },
    );

    test(
      'searching by partial name or roll number preserves attendance status',
      () {
        final provider = Injection.createAttendanceProvider(
          autoLoadSaved: false,
        );
        final targetStudent = provider.filteredStudents.first;
        final total = provider.totalStudents;

        provider.toggleAttendance(targetStudent.id);
        expect(provider.absentCount, 1);

        provider.searchStudents(
          targetStudent.name.substring(0, 3).toLowerCase(),
        );
        expect(
          provider.filteredStudents.any((s) => s.id == targetStudent.id),
          isTrue,
        );
        expect(
          provider.filteredStudents
              .firstWhere((s) => s.id == targetStudent.id)
              .isPresent,
          isFalse,
        );
        expect(provider.totalStudents, total);
        expect(provider.absentCount, 1);

        provider.searchStudents(targetStudent.rollNo.toString().substring(1));
        expect(
          provider.filteredStudents.any((s) => s.id == targetStudent.id),
          isTrue,
        );

        provider.searchStudents('');
        expect(provider.filteredStudents.length, total);
        expect(
          provider.filteredStudents
              .firstWhere((s) => s.id == targetStudent.id)
              .isPresent,
          isFalse,
        );
      },
    );

    test(
      'saveOffline and loadSavedAttendance persist and restore statuses',
      () async {
        final provider1 = Injection.createAttendanceProvider(
          autoLoadSaved: false,
        );
        final secondStudentId = provider1.filteredStudents[1].id;
        provider1.toggleAttendance(secondStudentId);

        final saved = await provider1.saveOffline();
        expect(saved, isTrue);

        final provider2 = Injection.createAttendanceProvider(
          autoLoadSaved: false,
        );
        await provider2.loadSavedAttendance();

        expect(provider2.absentCount, 1);
        expect(
          provider2.filteredStudents
              .firstWhere((s) => s.id == secondStudentId)
              .isPresent,
          isFalse,
        );
      },
    );

    test(
      'corrupted saved JSON falls back gracefully to default dataset',
      () async {
        SharedPreferences.setMockInitialValues({
          StudentLocalDataSourceImpl.attendanceStorageKey: '{corrupted_json',
        });

        final provider = Injection.createAttendanceProvider(
          autoLoadSaved: false,
        );
        await provider.loadSavedAttendance();

        expect(provider.totalStudents, greaterThanOrEqualTo(8));
        expect(provider.presentCount, provider.totalStudents);
        expect(provider.absentCount, 0);
      },
    );

    test(
      'buildSyncPayload formats date and includes only absent student IDs',
      () {
        final provider = Injection.createAttendanceProvider(
          autoLoadSaved: false,
        );
        final s1 = provider.filteredStudents[0].id;
        final s3 = provider.filteredStudents[2].id;
        provider.toggleAttendance(s1);
        provider.toggleAttendance(s3);

        final payload = provider.buildSyncPayload(
          currentDate: DateTime(2026, 12, 9),
        );

        expect(payload['date'], '2026-12-09');
        expect(payload['absent_ids'], [s1, s3]);
      },
    );
  });

  group('Task 2.1: NoticeProvider unit tests', () {
    test('fetchNotices transitions to success with 6 notices', () async {
      final provider = Injection.createNoticeProvider(
        httpClient: createSuccessNoticeClient(),
      );

      expect(provider.status, NoticeStatus.initial);
      await provider.fetchNotices();

      expect(provider.status, NoticeStatus.success);
      expect(provider.notices.length, 6);
      expect(provider.errorMessage, isNull);
    });

    test(
      'fetchNotices transitions to user-friendly error on failure',
      () async {
        final failingClient = MockClient((_) async {
          throw const SocketException('Failed host lookup');
        });
        final provider = Injection.createNoticeProvider(
          httpClient: failingClient,
        );

        await provider.fetchNotices();

        expect(provider.status, NoticeStatus.error);
        expect(provider.errorMessage, isNotNull);
        expect(provider.errorMessage, isNot(contains('SocketException')));
      },
    );
  });

  group('Task 1, 2 & 3: App widget & routing tests', () {
    testWidgets(
      'uses ListView on mobile (<600px) and displays Phone Not Updated',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          SchoolAttendanceApp(
            attendanceProvider: Injection.createAttendanceProvider(
              autoLoadSaved: false,
            ),
            noticeProvider: Injection.createNoticeProvider(
              httpClient: createSuccessNoticeClient(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ListView), findsOneWidget);
        expect(find.byType(GridView), findsNothing);
        await tester.scrollUntilVisible(
          find.text('Phone Not Updated'),
          150,
          scrollable: find.descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          ),
        );
        expect(find.text('Phone Not Updated'), findsAtLeastNWidgets(1));
        expect(find.text('Save Offline'), findsOneWidget);
        expect(find.text('Sync to Server'), findsOneWidget);
      },
    );

    testWidgets('uses GridView on tablet/desktop (>=600px)', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(900, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        SchoolAttendanceApp(
          attendanceProvider: Injection.createAttendanceProvider(
            autoLoadSaved: false,
          ),
          noticeProvider: Injection.createNoticeProvider(
            httpClient: createSuccessNoticeClient(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('Sync to Server & Save Offline show SnackBar feedback', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(450, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        SchoolAttendanceApp(
          attendanceProvider: Injection.createAttendanceProvider(
            autoLoadSaved: false,
          ),
          noticeProvider: Injection.createNoticeProvider(
            httpClient: createSuccessNoticeClient(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Sync with 0 absent students
      await tester.tap(find.text('Sync to Server'));
      await tester.pumpAndSettle();
      expect(
        find.text('All students are present. No absent records to sync.'),
        findsOneWidget,
      );

      // Mark 1 student absent and sync
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sync to Server'));
      await tester.pumpAndSettle();
      expect(
        find.text('Attendance sync completed: 1 absent record prepared.'),
        findsOneWidget,
      );

      // Save Offline
      await tester.tap(find.text('Save Offline'));
      await tester.pumpAndSettle();
      expect(
        find.text('Attendance saved offline successfully.'),
        findsOneWidget,
      );
    });

    testWidgets('Notices tab loads notices and supports Retry on error', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(450, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var shouldFail = true;
      final flakyClient = MockClient((_) async {
        if (shouldFail) {
          return http.Response('Server Error', 500);
        }
        return http.Response(
          jsonEncode([
            {'id': 1, 'title': 'PTA Meeting', 'body': 'Friday at 10 AM.'},
          ]),
          200,
        );
      });

      await tester.pumpWidget(
        SchoolAttendanceApp(
          attendanceProvider: Injection.createAttendanceProvider(
            autoLoadSaved: false,
          ),
          noticeProvider: Injection.createNoticeProvider(
            httpClient: flakyClient,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Notices tab
      await tester.tap(find.text('Notices'));
      await tester.pumpAndSettle();

      expect(find.text('Could Not Load Notices'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      // Retry after fixing response
      shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('PTA Meeting'), findsOneWidget);
    });

    testWidgets(
      'GoRouter blocks Teacher from Fees Defaulters Report and allows School Admin',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(450, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final roleProvider = RoleProvider();

        await tester.pumpWidget(
          SchoolAttendanceApp(
            roleProvider: roleProvider,
            attendanceProvider: Injection.createAttendanceProvider(
              autoLoadSaved: false,
            ),
            noticeProvider: Injection.createNoticeProvider(
              httpClient: createSuccessNoticeClient(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Teacher role: clicking Fees Defaulters Report is blocked
        await tester.tap(find.text('Fees Defaulters Report'));
        await tester.pumpAndSettle();

        expect(find.byType(FeesDefaultersReportScreen), findsNothing);
        expect(
          find.text('Access Denied: Admin Privileges Required'),
          findsOneWidget,
        );

        // Switch to School Admin via Role Switcher
        await tester.tap(find.text('Teacher'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('School Admin').last);
        await tester.pumpAndSettle();

        // Now Fees Defaulters Report is accessible
        await tester.tap(find.text('Fees Defaulters Report'));
        await tester.pumpAndSettle();

        expect(find.byType(FeesDefaultersReportScreen), findsOneWidget);
        expect(find.text('Admin Access Granted'), findsOneWidget);
      },
    );

    testWidgets(
      'Direct route access to /fees-defaulters is blocked for Teacher',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(450, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          SchoolAttendanceApp(
            attendanceProvider: Injection.createAttendanceProvider(
              autoLoadSaved: false,
            ),
            noticeProvider: Injection.createNoticeProvider(
              httpClient: createSuccessNoticeClient(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final element = tester.element(find.byType(Scaffold).first);
        final role = element.read<RoleProvider>().currentRole;
        expect(role, UserRole.teacher);

        // Simulate direct route navigation to protected route
        GoRouter.of(element).go('/fees-defaulters');
        await tester.pumpAndSettle();

        expect(find.byType(FeesDefaultersReportScreen), findsNothing);
        expect(
          find.text('Access Denied: Admin Privileges Required'),
          findsOneWidget,
        );
      },
    );
  });

  group('Phase 5 Audit: Models, RoleProvider, Responsive Widths & Restart Flow', () {
    test('StudentModel and NoticeModel serialize and deserialize safely', () {
      const student = StudentModel(
        id: 'stu_99',
        rollNo: 199,
        name: 'Test Student',
        guardianPhone: null,
        isPresent: false,
      );
      final studentRoundTrip = StudentModel.fromJson(student.toJson());
      expect(studentRoundTrip, student);
      expect(studentRoundTrip.guardianPhone, isNull);
      expect(studentRoundTrip.isPresent, isFalse);

      final notice = NoticeModel.fromJson({
        'id': 42,
        'title': 'Holiday Notice',
        'body': 'School closed tomorrow.',
      });
      expect(notice.id, 42);
      expect(notice.title, 'Holiday Notice');
      expect(notice.body, 'School closed tomorrow.');
      expect(notice.toJson()['id'], 42);
    });

    test('RoleProvider switches roles and notifies listeners', () {
      final roleProvider = RoleProvider();
      var notifications = 0;
      roleProvider.addListener(() => notifications++);

      expect(roleProvider.currentRole, UserRole.teacher);
      expect(roleProvider.isAdmin, isFalse);

      roleProvider.setRole(UserRole.schoolAdmin);
      expect(roleProvider.currentRole, UserRole.schoolAdmin);
      expect(roleProvider.isAdmin, isTrue);
      expect(notifications, 1);

      roleProvider.setRole(UserRole.teacher);
      expect(roleProvider.currentRole, UserRole.teacher);
      expect(roleProvider.isAdmin, isFalse);
      expect(notifications, 2);
    });

    for (final width in [360.0, 390.0, 430.0, 600.0, 768.0, 1024.0, 1440.0]) {
      testWidgets('Responsive layout renders without overflow at ${width}px', (
        WidgetTester tester,
      ) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          SchoolAttendanceApp(
            attendanceProvider: Injection.createAttendanceProvider(
              autoLoadSaved: false,
            ),
            noticeProvider: Injection.createNoticeProvider(
              httpClient: createSuccessNoticeClient(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        if (width < 600) {
          expect(find.byType(ListView), findsOneWidget);
          expect(find.byType(GridView), findsNothing);
        } else {
          expect(find.byType(GridView), findsOneWidget);
          expect(find.byType(ListView), findsNothing);
        }
      });
    }

    testWidgets(
      'End-to-end persistence flow: mark Student 2 & 5 absent, Save Offline, restart & verify',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(450, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          SchoolAttendanceApp(
            attendanceProvider: Injection.createAttendanceProvider(
              autoLoadSaved: false,
            ),
            noticeProvider: Injection.createNoticeProvider(
              httpClient: createSuccessNoticeClient(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Mark Student 2 (index 1) and Student 5 (index 4) absent via provider/UI
        final switches = find.byType(Switch);
        await tester.tap(switches.at(1));
        await tester.pumpAndSettle();

        final element = tester.element(find.byType(Scaffold).first);
        final firstProvider = element.read<AttendanceProvider>();
        final stu2Id = firstProvider.filteredStudents[1].id;
        final stu5Id = firstProvider.filteredStudents[4].id;
        firstProvider.toggleAttendance(stu5Id);
        await tester.pumpAndSettle();

        expect(firstProvider.absentCount, 2);

        await tester.tap(find.text('Save Offline'));
        await tester.pumpAndSettle();

        // Simulate complete app restart with fresh provider reading SharedPreferences
        final restartedProvider = Injection.createAttendanceProvider(
          autoLoadSaved: false,
        );
        await restartedProvider.loadSavedAttendance();

        await tester.pumpWidget(
          SchoolAttendanceApp(
            attendanceProvider: restartedProvider,
            noticeProvider: Injection.createNoticeProvider(
              httpClient: createSuccessNoticeClient(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(restartedProvider.absentCount, 2);
        expect(
          restartedProvider.filteredStudents
              .firstWhere((s) => s.id == stu2Id)
              .isPresent,
          isFalse,
        );
        expect(
          restartedProvider.filteredStudents
              .firstWhere((s) => s.id == stu5Id)
              .isPresent,
          isFalse,
        );
      },
    );
  });
}
