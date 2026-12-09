import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/auth/role_provider.dart';
import '../../../core/routing/app_router.dart';
import '../../../features/attendance/presentation/screens/attendance_screen.dart';
import '../../../features/notices/presentation/screens/notice_screen.dart';

/// Main application shell hosting Attendance and Notices tabs, Role Switcher,
/// and navigation to the role-protected Fees Defaulters Report.
class HomeShellScreen extends StatefulWidget {
  final bool accessDenied;

  const HomeShellScreen({
    super.key,
    this.accessDenied = false,
  });

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentRole = context.select<RoleProvider, UserRole>(
      (provider) => provider.currentRole,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _selectedIndex == 0 ? 'Mark Attendance' : 'School Notices',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Class 10 - Section A',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _RoleSwitcher(
              currentRole: currentRole,
              onChanged: (role) => context.read<RoleProvider>().setRole(role),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            color: theme.colorScheme.outlineVariant,
          ),
        ),
      ),
      body: Column(
        children: [
          if (widget.accessDenied)
            _AccessDeniedBanner(
              onDismiss: () => context.go(AppRouter.homePath),
            ),
          _AdminReportStrip(
            isAdmin: currentRole == UserRole.schoolAdmin,
            onOpenReport: () => context.go(AppRouter.feesDefaultersPath),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: const [
                AttendanceScreen(),
                NoticeScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Attendance',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign_rounded),
            label: 'Notices',
          ),
        ],
      ),
    );
  }
}

class _RoleSwitcher extends StatelessWidget {
  final UserRole currentRole;
  final ValueChanged<UserRole> onChanged;

  const _RoleSwitcher({
    required this.currentRole,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<UserRole>(
          value: currentRole,
          isDense: true,
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(Icons.arrow_drop_down_rounded),
          items: UserRole.values
              .map(
                (role) => DropdownMenuItem<UserRole>(
                  value: role,
                  child: Text(
                    role.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ),
    );
  }
}

class _AdminReportStrip extends StatelessWidget {
  final bool isAdmin;
  final VoidCallback onOpenReport;

  const _AdminReportStrip({
    required this.isAdmin,
    required this.onOpenReport,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isAdmin
                    ? Icons.verified_user_rounded
                    : Icons.lock_outline_rounded,
                size: 18,
                color: isAdmin
                    ? const Color(0xFF047857)
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                isAdmin ? 'Admin Mode' : 'Teacher Mode',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: onOpenReport,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.receipt_long_rounded, size: 18),
            label: const Text('Fees Defaulters Report'),
          ),
        ],
      ),
    );
  }
}

class _AccessDeniedBanner extends StatelessWidget {
  final VoidCallback onDismiss;

  const _AccessDeniedBanner({required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFFFFF1F2),
      child: Row(
        children: [
          const Icon(
            Icons.gpp_bad_rounded,
            color: Color(0xFFBE123C),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Access Denied: Admin Privileges Required',
              style: theme.textTheme.labelLarge?.copyWith(
                color: const Color(0xFFBE123C),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            icon: const Icon(
              Icons.close_rounded,
              color: Color(0xFFBE123C),
              size: 18,
            ),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}
