import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/student.dart';
import '../providers/attendance_provider.dart';
import 'student_card.dart';

/// Responsive list/grid of students using [LayoutBuilder].
class StudentList extends StatelessWidget {
  const StudentList({super.key});

  static const double _tabletBreakpoint = 600;

  int _crossAxisCountForWidth(double width) {
    if (width >= 1350) return 4;
    if (width >= 960) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AttendanceProvider, List<Student>>(
      selector: (_, provider) => provider.filteredStudents,
      builder: (context, students, _) {
        if (students.isEmpty) {
          return const _EmptySearchState();
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isTabletOrDesktop = constraints.maxWidth >= _tabletBreakpoint;

            if (!isTabletOrDesktop) {
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: students.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final student = students[index];
                  return StudentCard(
                    student: student,
                    onToggleAttendance: () => context
                        .read<AttendanceProvider>()
                        .toggleAttendance(student.id),
                  );
                },
              );
            }

            final crossAxisCount = _crossAxisCountForWidth(
              constraints.maxWidth,
            );

            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 138,
              ),
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];
                return StudentCard(
                  student: student,
                  onToggleAttendance: () => context
                      .read<AttendanceProvider>()
                      .toggleAttendance(student.id),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_search_rounded,
              size: 56,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              'No students found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try searching with a different student name or roll number.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
