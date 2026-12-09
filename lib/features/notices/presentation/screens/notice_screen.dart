import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/notice_provider.dart';
import '../widgets/notice_card.dart';

/// Screen displaying school notices fetched from the REST API.
class NoticeScreen extends StatefulWidget {
  const NoticeScreen({super.key});

  @override
  State<NoticeScreen> createState() => _NoticeScreenState();
}

class _NoticeScreenState extends State<NoticeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<NoticeProvider>();
      if (provider.status == NoticeStatus.initial) {
        provider.fetchNotices();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NoticeProvider>(
      builder: (context, provider, _) {
        switch (provider.status) {
          case NoticeStatus.initial:
          case NoticeStatus.loading:
            return const _NoticesLoadingState();
          case NoticeStatus.error:
            return _NoticesErrorState(
              message:
                  provider.errorMessage ??
                  'Unable to load school notices right now.',
              onRetry: provider.fetchNotices,
            );
          case NoticeStatus.success:
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return NoticeCard(notice: provider.notices[index]);
              },
            );
        }
      },
    );
  }
}

class _NoticesLoadingState extends StatelessWidget {
  const _NoticesLoadingState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 14),
          Text(
            'Loading school notices...',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticesErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _NoticesErrorState({required this.message, required this.onRetry});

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
              Icons.cloud_off_rounded,
              size: 56,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 14),
            Text(
              'Could Not Load Notices',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
