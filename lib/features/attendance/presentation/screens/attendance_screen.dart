import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/attendance_provider.dart';
import '../widgets/attendance_search_field.dart';
import '../widgets/attendance_summary.dart';
import '../widgets/student_list.dart';

/// Teacher Attendance Marking Screen for the school management application.
class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  Future<void> _handleSaveOffline(BuildContext context) async {
    final provider = context.read<AttendanceProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final success = await provider.saveOffline();

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Attendance saved offline successfully.'
                : 'Unable to save attendance offline. Please try again.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleSyncToServer(BuildContext context) {
    final provider = context.read<AttendanceProvider>();
    final absentCount = provider.syncToServer();

    final message = absentCount == 0
        ? 'All students are present. No absent records to sync.'
        : 'Attendance sync completed: $absentCount absent '
              '${absentCount == 1 ? 'record' : 'records'} prepared.';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.select<AttendanceProvider, bool>(
      (provider) => provider.isSaving,
    );

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AttendanceSearchField(),
                const SizedBox(height: 14),
                const AttendanceSummary(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isSaving
                            ? null
                            : () => _handleSaveOffline(context),
                        icon: isSaving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_alt_rounded, size: 18),
                        label: const Text('Save Offline'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _handleSyncToServer(context),
                        icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                        label: const Text('Sync to Server'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          const Expanded(child: StudentList()),
        ],
      ),
    );
  }
}
