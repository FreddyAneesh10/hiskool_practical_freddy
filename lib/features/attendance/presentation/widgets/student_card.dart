import 'package:flutter/material.dart';

import '../../domain/entities/student.dart';

/// Card displaying an individual student's details and attendance toggle.
class StudentCard extends StatelessWidget {
  final Student student;
  final VoidCallback onToggleAttendance;

  const StudentCard({
    super.key,
    required this.student,
    required this.onToggleAttendance,
  });

  static const _presentColor = Color(0xFF047857);
  static const _presentBg = Color(0xFFECFDF5);
  static const _absentColor = Color(0xFFBE123C);
  static const _absentBg = Color(0xFFFFF1F2);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPresent = student.isPresent;
    final statusColor = isPresent ? _presentColor : _absentColor;
    final statusBg = isPresent ? _presentBg : _absentBg;

    final hasPhone =
        student.guardianPhone != null &&
        student.guardianPhone!.trim().isNotEmpty;
    final phoneDisplay = hasPhone
        ? student.guardianPhone!
        : 'Phone Not Updated';

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isPresent
              ? theme.colorScheme.outlineVariant
              : _absentColor.withValues(alpha: 0.35),
          width: isPresent ? 1 : 1.3,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Roll #${student.rollNo}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isPresent ? 'Present' : 'Absent',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        student.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            hasPhone
                                ? Icons.phone_outlined
                                : Icons.phone_disabled_outlined,
                            size: 15,
                            color: hasPhone
                                ? theme.colorScheme.onSurfaceVariant
                                : theme.colorScheme.error,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              phoneDisplay,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: hasPhone
                                    ? theme.colorScheme.onSurfaceVariant
                                    : theme.colorScheme.error,
                                fontStyle: hasPhone
                                    ? FontStyle.normal
                                    : FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch.adaptive(
                  value: isPresent,
                  activeTrackColor: _presentColor,
                  onChanged: (_) => onToggleAttendance(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
