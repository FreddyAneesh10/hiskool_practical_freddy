import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../domain/entities/student.dart';
import '../../domain/usecases/get_saved_attendance.dart';
import '../../domain/usecases/get_students.dart';
import '../../domain/usecases/save_attendance.dart';
import '../../domain/usecases/search_students.dart';
import '../../domain/usecases/update_attendance.dart';

class AttendanceProvider extends ChangeNotifier {
  final GetStudents _getStudents;
  final UpdateAttendance _updateAttendance;
  final SearchStudents _searchStudents;
  final SaveAttendance _saveAttendance;
  final GetSavedAttendance _getSavedAttendance;

  List<Student> _students = const [];
  String _searchQuery = '';
  bool _isSaving = false;

  AttendanceProvider({
    required GetStudents getStudents,
    required UpdateAttendance updateAttendance,
    required SearchStudents searchStudents,
    required SaveAttendance saveAttendance,
    required GetSavedAttendance getSavedAttendance,
  }) : _getStudents = getStudents,
       _updateAttendance = updateAttendance,
       _searchStudents = searchStudents,
       _saveAttendance = saveAttendance,
       _getSavedAttendance = getSavedAttendance;

  String get searchQuery => _searchQuery;

  bool get isSaving => _isSaving;

  int get totalStudents => _students.length;

  int get presentCount =>
      _students.where((student) => student.isPresent).length;

  int get absentCount =>
      _students.where((student) => !student.isPresent).length;

  List<Student> get filteredStudents =>
      _searchStudents(_students, _searchQuery);

  void loadStudents() {
    _students = _getStudents();
    notifyListeners();
  }

  Future<void> loadSavedAttendance() async {
    _students = await _getSavedAttendance();
    notifyListeners();
  }

  void toggleAttendance(String studentId) {
    _students = _updateAttendance(studentId);
    notifyListeners();
  }

  void searchStudents(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<bool> saveOffline() async {
    _isSaving = true;
    notifyListeners();

    try {
      await _saveAttendance(_students);
      return true;
    } catch (e) {
      debugPrint('Failed to save attendance offline: $e');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> buildSyncPayload({DateTime? currentDate}) {
    final now = currentDate ?? DateTime.now();
    final formattedDate =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    final absentIds = _students
        .where((student) => !student.isPresent)
        .map((student) => student.id)
        .toList(growable: false);

    return {'date': formattedDate, 'absent_ids': absentIds};
  }

  int syncToServer({DateTime? currentDate}) {
    final payload = buildSyncPayload(currentDate: currentDate);
    final absentIds = payload['absent_ids'] as List<dynamic>;
    final prettyJson = const JsonEncoder.withIndent('  ').convert(payload);
    debugPrint('Simulated Attendance Sync Payload:\n$prettyJson');
    return absentIds.length;
  }
}
