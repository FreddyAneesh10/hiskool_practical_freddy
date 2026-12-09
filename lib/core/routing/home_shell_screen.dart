import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/attendance/presentation/screens/attendance_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/notices/presentation/screens/notice_screen.dart';
import '../auth/role_provider.dart';
import '../theme/app_theme.dart';
import 'app_router.dart';

class HomeShellScreen extends StatefulWidget {
  final bool accessDenied;

  const HomeShellScreen({super.key, this.accessDenied = false});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _selectedIndex = 0;

  static const _titles = [
    'Dashboard',
    'Student Attendance',
    'School Notices',
  ];

  static const _subtitles = [
    'School overview & daily metrics',
    'Class 10 - Section A',
    'Official announcements & circulars',
  ];

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentRole = context.select<RoleProvider, UserRole>(
      (provider) => provider.currentRole,
    );
    final isAdmin = currentRole == UserRole.schoolAdmin;

    final bodyContent = Column(
      children: [
        if (widget.accessDenied)
          _AccessDeniedBanner(
            onDismiss: () => context.go(AppRouter.homePath),
          ),
        Expanded(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              DashboardScreen(
                onNavigateTab: _selectTab,
                onOpenFeesReport: () => context.go(AppRouter.feesDefaultersPath),
              ),
              const AttendanceScreen(),
              const NoticeScreen(),
            ],
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktopOrTablet = constraints.maxWidth >= 840;

        if (isDesktopOrTablet) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Row(
              children: [
                _SidebarNavigation(
                  selectedIndex: _selectedIndex,
                  currentRole: currentRole,
                  isAdmin: isAdmin,
                  onSelectTab: _selectTab,
                  onOpenFeesReport: () =>
                      context.go(AppRouter.feesDefaultersPath),
                  onRoleChanged: (role) =>
                      context.read<RoleProvider>().setRole(role),
                ),
                Expanded(
                  child: Column(
                    children: [
                      _DesktopTopBar(
                        title: _titles[_selectedIndex],
                        subtitle: _subtitles[_selectedIndex],
                        currentRole: currentRole,
                        onRoleChanged: (role) =>
                            context.read<RoleProvider>().setRole(role),
                      ),
                      Expanded(child: bodyContent),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _titles[_selectedIndex],
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  _subtitles[_selectedIndex],
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _RoleSwitcher(
                  currentRole: currentRole,
                  onChanged: (role) =>
                      context.read<RoleProvider>().setRole(role),
                ),
              ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1),
            ),
          ),
          body: bodyContent,
          bottomNavigationBar: NavigationBar(
            backgroundColor: AppColors.surface,
            indicatorColor: AppColors.primarySoft,
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(
                  Icons.dashboard_rounded,
                  color: AppColors.primary,
                ),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.fact_check_outlined),
                selectedIcon: Icon(
                  Icons.fact_check_rounded,
                  color: AppColors.primary,
                ),
                label: 'Attendance',
              ),
              NavigationDestination(
                icon: Icon(Icons.campaign_outlined),
                selectedIcon: Icon(
                  Icons.campaign_rounded,
                  color: AppColors.primary,
                ),
                label: 'Notices',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SidebarNavigation extends StatelessWidget {
  final int selectedIndex;
  final UserRole currentRole;
  final bool isAdmin;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onOpenFeesReport;
  final ValueChanged<UserRole> onRoleChanged;

  const _SidebarNavigation({
    required this.selectedIndex,
    required this.currentRole,
    required this.isAdmin,
    required this.onSelectTab,
    required this.onOpenFeesReport,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 256,
      decoration: const BoxDecoration(
        color: AppColors.primary,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'HiSkool ERP',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'School Portal',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.12)),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _SidebarItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  selected: selectedIndex == 0,
                  onTap: () => onSelectTab(0),
                ),
                const SizedBox(height: 4),
                _SidebarItem(
                  icon: Icons.fact_check_rounded,
                  label: 'Attendance',
                  selected: selectedIndex == 1,
                  onTap: () => onSelectTab(1),
                ),
                const SizedBox(height: 4),
                _SidebarItem(
                  icon: Icons.campaign_rounded,
                  label: 'Notices',
                  selected: selectedIndex == 2,
                  onTap: () => onSelectTab(2),
                ),
                if (isAdmin) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Text(
                      'ADMINISTRATION',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.5),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  _SidebarItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'Fees Defaulters',
                    selected: false,
                    onTap: onOpenFeesReport,
                  ),
                ],
              ],
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.12)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.secondary,
                    child: Icon(
                      isAdmin
                          ? Icons.admin_panel_settings_rounded
                          : Icons.person_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentRole.label,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          isAdmin ? 'Full Access' : 'Class 10-A',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? Colors.white.withValues(alpha: 0.14)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        hoverColor: Colors.white.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.72),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
              if (selected)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopTopBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final UserRole currentRole;
  final ValueChanged<UserRole> onRoleChanged;

  const _DesktopTopBar({
    required this.title,
    required this.subtitle,
    required this.currentRole,
    required this.onRoleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          _RoleSwitcher(
            currentRole: currentRole,
            onChanged: onRoleChanged,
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
      color: AppColors.errorSoft,
      child: Row(
        children: [
          const Icon(Icons.gpp_bad_rounded, color: AppColors.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Access Denied: Fees Defaulters Report is restricted to School Admin.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 18),
            color: AppColors.error,
            tooltip: 'Dismiss',
          ),
        ],
      ),
    );
  }
}

class _RoleSwitcher extends StatelessWidget {
  final UserRole currentRole;
  final ValueChanged<UserRole> onChanged;

  const _RoleSwitcher({required this.currentRole, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<UserRole>(
          value: currentRole,
          isDense: true,
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          style: theme.textTheme.labelMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          items: UserRole.values
              .map(
                (role) => DropdownMenuItem<UserRole>(
                  value: role,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        role == UserRole.schoolAdmin
                            ? Icons.admin_panel_settings_rounded
                            : Icons.person_rounded,
                        size: 16,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(width: 6),
                      Text(role.label),
                    ],
                  ),
                ),
              )
              .toList(),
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
