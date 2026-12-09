import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/attendance_provider.dart';

/// Displays real-time attendance summary counts for all students.
class AttendanceSummary extends StatelessWidget {
  const AttendanceSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<AttendanceProvider, ({int total, int present, int absent})>(
      selector: (_, provider) => (
        total: provider.totalStudents,
        present: provider.presentCount,
        absent: provider.absentCount,
      ),
      builder: (context, stats, _) {
        return Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Total Students',
                count: stats.total,
                icon: Icons.groups_rounded,
                accentColor: const Color(0xFF1E3A8A),
                backgroundColor: const Color(0xFFEFF6FF),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                label: 'Present',
                count: stats.present,
                icon: Icons.check_circle_rounded,
                accentColor: const Color(0xFF047857),
                backgroundColor: const Color(0xFFECFDF5),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SummaryCard(
                label: 'Absent',
                count: stats.absent,
                icon: Icons.cancel_rounded,
                accentColor: const Color(0xFFBE123C),
                backgroundColor: const Color(0xFFFFF1F2),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;

  const _SummaryCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accentColor),
              const Spacer(),
              Text(
                '$count',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: accentColor.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
