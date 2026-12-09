import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/attendance_provider.dart';

/// Reusable search input for filtering students by name or roll number.
class AttendanceSearchField extends StatefulWidget {
  const AttendanceSearchField({super.key});

  @override
  State<AttendanceSearchField> createState() => _AttendanceSearchFieldState();
}

class _AttendanceSearchFieldState extends State<AttendanceSearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _controller.clear();
    context.read<AttendanceProvider>().searchStudents('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasQuery = context.select<AttendanceProvider, bool>(
      (provider) => provider.searchQuery.isNotEmpty,
    );

    return TextField(
      controller: _controller,
      onChanged: (value) =>
          context.read<AttendanceProvider>().searchStudents(value),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search by student name or roll number...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: hasQuery
            ? IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.clear_rounded),
                onPressed: _clearSearch,
              )
            : null,
        filled: true,
        fillColor: theme.colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
