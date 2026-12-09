import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/auth/role_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../attendance/presentation/providers/attendance_provider.dart';
import '../../../notices/presentation/providers/notice_provider.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenFeesReport;

  const DashboardScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenFeesReport,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final attendance = context.read<AttendanceProvider>();
      if (attendance.totalStudents == 0) {
        attendance.loadSavedAttendance();
      }
      final notices = context.read<NoticeProvider>();
      if (notices.status == NoticeStatus.initial) {
        notices.fetchNotices();
      }
    });
  }

  String _formattedDate() {
    final now = DateTime.now();
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final weekday = weekdays[now.weekday - 1];
    final month = months[now.month - 1];
    return '$weekday, $month ${now.day}, ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final role = context.select<RoleProvider, UserRole>((p) => p.currentRole);
    final isAdmin = role == UserRole.schoolAdmin;
    final attendance = context.watch<AttendanceProvider>();
    final notices = context.watch<NoticeProvider>();

    final total = attendance.totalStudents;
    final present = attendance.presentCount;
    final absent = attendance.absentCount;
    final percentage = total == 0 ? 0.0 : (present / total) * 100;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WelcomeBanner(
                roleLabel: role.label,
                isAdmin: isAdmin,
                dateText: _formattedDate(),
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final crossAxisCount = width >= 960
                      ? 4
                      : width >= 600
                          ? 2
                          : 1;
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: width >= 960
                        ? 1.9
                        : width >= 600
                            ? 2.2
                            : 3.1,
                    children: [
                      _StatCard(
                        title: 'Total Students',
                        value: '$total',
                        subtitle: 'Class 10 - Section A',
                        icon: Icons.groups_rounded,
                        accent: AppColors.primary,
                        softBg: AppColors.primarySoft,
                      ),
                      _StatCard(
                        title: 'Present Today',
                        value: '$present',
                        subtitle: 'Marked present',
                        icon: Icons.check_circle_rounded,
                        accent: AppColors.success,
                        softBg: AppColors.successSoft,
                      ),
                      _StatCard(
                        title: 'Absent Today',
                        value: '$absent',
                        subtitle: 'Requires follow-up',
                        icon: Icons.cancel_rounded,
                        accent: AppColors.error,
                        softBg: AppColors.errorSoft,
                      ),
                      _StatCard(
                        title: 'Attendance Rate',
                        value: '${percentage.toStringAsFixed(0)}%',
                        subtitle: total == 0 ? 'No records' : '$present of $total present',
                        icon: Icons.analytics_rounded,
                        accent: AppColors.secondary,
                        softBg: AppColors.primarySoft,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 860;
                  final summaryCard = _AttendanceVisualizationCard(
                    present: present,
                    absent: absent,
                    total: total,
                    percentage: percentage,
                  );
                  final quickActionsCard = _QuickActionsCard(
                    isAdmin: isAdmin,
                    onMarkAttendance: () => widget.onNavigateTab(1),
                    onViewNotices: () => widget.onNavigateTab(2),
                    onOpenFeesReport: widget.onOpenFeesReport,
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: summaryCard),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: quickActionsCard),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      summaryCard,
                      const SizedBox(height: 16),
                      quickActionsCard,
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              _RecentNoticesCard(
                notices: notices,
                onViewAll: () => widget.onNavigateTab(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final String roleLabel;
  final bool isAdmin;
  final String dateText;

  const _WelcomeBanner({
    required this.roleLabel,
    required this.isAdmin,
    required this.dateText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 12,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'HiSkool Academy • $roleLabel',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Welcome back, $roleLabel',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isAdmin
                    ? 'Monitor school-wide attendance, notices, and fee reports.'
                    : 'Track daily class attendance and stay updated with school notices.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  dateText,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color softBg;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.softBg,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: softBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: theme.textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceVisualizationCard extends StatelessWidget {
  final int present;
  final int absent;
  final int total;
  final double percentage;

  const _AttendanceVisualizationCard({
    required this.present,
    required this.absent,
    required this.total,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = total == 0 ? 0.0 : (present / total).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Attendance Summary', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'Real-time breakdown for Class 10 - Section A',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${percentage.toStringAsFixed(1)}% Present',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 12,
              backgroundColor: AppColors.errorSoft,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _LegendDot(
                color: AppColors.success,
                label: 'Present ($present)',
              ),
              const SizedBox(width: 20),
              _LegendDot(
                color: AppColors.error,
                label: 'Absent ($absent)',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _QuickActionsCard extends StatelessWidget {
  final bool isAdmin;
  final VoidCallback onMarkAttendance;
  final VoidCallback onViewNotices;
  final VoidCallback onOpenFeesReport;

  const _QuickActionsCard({
    required this.isAdmin,
    required this.onMarkAttendance,
    required this.onViewNotices,
    required this.onOpenFeesReport,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Actions', style: theme.textTheme.titleMedium),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onMarkAttendance,
              icon: const Icon(Icons.fact_check_rounded, size: 18),
              label: const Text('Mark Attendance'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onViewNotices,
              icon: const Icon(Icons.campaign_rounded, size: 18),
              label: const Text('View School Notices'),
            ),
          ),
          if (isAdmin) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onOpenFeesReport,
                icon: const Icon(Icons.receipt_long_rounded, size: 18),
                label: const Text('Fees Defaulters Report'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecentNoticesCard extends StatelessWidget {
  final NoticeProvider notices;
  final VoidCallback onViewAll;

  const _RecentNoticesCard({
    required this.notices,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recent = notices.notices.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent School Notices', style: theme.textTheme.titleMedium),
              TextButton(
                onPressed: onViewAll,
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (notices.status == NoticeStatus.loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No notices available right now.',
                style: theme.textTheme.bodyMedium,
              ),
            )
          else
            Column(
              children: recent
                  .map(
                    (notice) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '#${notice.id}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    notice.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    notice.body,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}
