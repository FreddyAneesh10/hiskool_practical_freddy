import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';

class FeesDefaultersReportScreen extends StatelessWidget {
  const FeesDefaultersReportScreen({super.key});

  static const List<({String name, int rollNo, String amountDue, String status})>
      _sampleRows = [
    (
      name: 'Rohan Nair',
      rollNo: 103,
      amountDue: '₹ 4,500',
      status: 'Overdue (15d)',
    ),
    (
      name: 'Ananya Iyer',
      rollNo: 106,
      amountDue: '₹ 3,200',
      status: 'Overdue (7d)',
    ),
    (
      name: 'Ishaan Gupta',
      rollNo: 109,
      amountDue: '₹ 5,000',
      status: 'Overdue (30d)',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Home',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Fees Defaulters Report'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'School Admin Exclusive Report',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Pending tuition fee balances for Class 10 - Section A.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 600;
                    final cards = [
                      _ReportSummaryCard(
                        title: 'Total Defaulters',
                        value: '${_sampleRows.length}',
                        icon: Icons.people_outline_rounded,
                        accent: AppColors.warning,
                        softBg: AppColors.warningSoft,
                      ),
                      const _ReportSummaryCard(
                        title: 'Total Outstanding',
                        value: '₹ 12,700',
                        icon: Icons.account_balance_wallet_outlined,
                        accent: AppColors.error,
                        softBg: AppColors.errorSoft,
                      ),
                    ];
                    if (isWide) {
                      return Row(
                        children: [
                          Expanded(child: cards[0]),
                          const SizedBox(width: 14),
                          Expanded(child: cards[1]),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        cards[0],
                        const SizedBox(height: 12),
                        cards[1],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                        child: Text(
                          'Defaulter Records',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const Divider(height: 1),
                      ..._sampleRows.map(
                        (row) => Column(
                          children: [
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: AppColors.errorSoft,
                                child: Text(
                                  '${row.rollNo}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                              title: Text(
                                row.name,
                                style: theme.textTheme.titleSmall,
                              ),
                              subtitle: Text(
                                'Roll #${row.rollNo} • ${row.status}',
                                style: theme.textTheme.bodySmall,
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.errorSoft,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  row.amountDue,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            ),
                            if (row != _sampleRows.last)
                              const Divider(height: 1),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;
  final Color softBg;

  const _ReportSummaryCard({
    required this.title,
    required this.value,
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: softBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.labelMedium),
              const SizedBox(height: 2),
              Text(value, style: theme.textTheme.titleLarge),
            ],
          ),
        ],
      ),
    );
  }
}
