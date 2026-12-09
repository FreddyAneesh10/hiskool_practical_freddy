import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiskool_practical_freddy/core/di/injection.dart';
import 'package:hiskool_practical_freddy/features/attendance/presentation/providers/attendance_provider.dart';
import 'package:hiskool_practical_freddy/main.dart';
import 'package:provider/provider.dart';

void main() {
  group('AttendanceProvider unit tests', () {
    late AttendanceProvider provider;

    setUp(() {
      provider = Injection.createAttendanceProvider();
    });

    test('loads at least 8 students all initially present with >=2 null phones',
        () {
      expect(provider.totalStudents, greaterThanOrEqualTo(8));
      expect(provider.presentCount, provider.totalStudents);
      expect(provider.absentCount, 0);

      final nullPhoneCount = provider.filteredStudents
          .where((student) => student.guardianPhone == null)
          .length;
      expect(nullPhoneCount, greaterThanOrEqualTo(2));
    });

    test('toggling attendance updates present and absent counts immediately',
        () {
      final firstStudentId = provider.filteredStudents.first.id;
      final total = provider.totalStudents;

      provider.toggleAttendance(firstStudentId);
      expect(provider.presentCount, total - 1);
      expect(provider.absentCount, 1);

      provider.toggleAttendance(firstStudentId);
      expect(provider.presentCount, total);
      expect(provider.absentCount, 0);
    });

    test('searching by partial name or roll number preserves attendance status',
        () {
      final targetStudent = provider.filteredStudents.first;
      final total = provider.totalStudents;

      // Mark first student absent
      provider.toggleAttendance(targetStudent.id);
      expect(provider.absentCount, 1);

      // Search by partial lowercase name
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
      // Summary still represents all students
      expect(provider.totalStudents, total);
      expect(provider.absentCount, 1);

      // Search by partial roll number
      provider.searchStudents(targetStudent.rollNo.toString().substring(1));
      expect(
        provider.filteredStudents.any((s) => s.id == targetStudent.id),
        isTrue,
      );

      // Clear search restores full list and preserves absent status
      provider.searchStudents('');
      expect(provider.filteredStudents.length, total);
      expect(
        provider.filteredStudents
            .firstWhere((s) => s.id == targetStudent.id)
            .isPresent,
        isFalse,
      );
    });
  });

  group('AttendanceScreen widget tests', () {
    testWidgets('uses ListView on mobile (<600px) and displays Phone Not Updated',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const SchoolAttendanceApp());

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(GridView), findsNothing);
      expect(find.text('Phone Not Updated'), findsAtLeastNWidgets(1));
      expect(find.text('Total Students'), findsOneWidget);
      expect(find.text('Present'), findsAtLeastNWidgets(1));
      expect(find.text('Absent'), findsAtLeastNWidgets(1));
    });

    testWidgets('uses GridView on tablet/desktop (>=600px)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const SchoolAttendanceApp());

      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('toggling switch updates summary and search filters students',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(450, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const SchoolAttendanceApp());

      // Toggle the first visible switch
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(Switch).first);
      final provider = context.read<AttendanceProvider>();
      expect(provider.absentCount, 1);

      // Search for a non-existent student -> empty state
      await tester.enterText(find.byType(TextField), 'ZZZZZZ');
      await tester.pumpAndSettle();
      expect(find.text('No students found'), findsOneWidget);

      // Clear search -> list restored
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('No students found'), findsNothing);
      expect(provider.absentCount, 1);
    });
  });
}
