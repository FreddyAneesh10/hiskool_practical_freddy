import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_model.dart';

/// Contract for local student attendance storage.
abstract class StudentLocalDataSource {
  /// Returns all stored students.
  List<StudentModel> getStudents();

  /// Toggles the attendance status of the student matching [studentId]
  /// and returns the updated student list.
  List<StudentModel> toggleAttendance(String studentId);

  /// Serializes and saves [students] to local storage.
  Future<void> saveAttendance(List<StudentModel> students);

  /// Loads saved attendance from local storage, falling back to the default
  /// student list if no saved data exists or the stored JSON is corrupted.
  Future<List<StudentModel>> getSavedAttendance();
}

/// In-memory and SharedPreferences-backed local data source for student records.
class StudentLocalDataSourceImpl implements StudentLocalDataSource {
  static const String attendanceStorageKey = 'saved_attendance_students_v1';

  final Future<SharedPreferences> Function() _prefsProvider;

  StudentLocalDataSourceImpl({
    Future<SharedPreferences> Function()? prefsProvider,
  }) : _prefsProvider = prefsProvider ?? SharedPreferences.getInstance;

  final List<StudentModel> _students = [
    const StudentModel(
      id: 'stu_01',
      rollNo: 101,
      name: 'Aarav Sharma',
      guardianPhone: '+91 98765 43210',
      isPresent: true,
    ),
    const StudentModel(
      id: 'stu_02',
      rollNo: 102,
      name: 'Diya Patel',
      guardianPhone: '+91 98234 56789',
      isPresent: true,
    ),
    const StudentModel(
      id: 'stu_03',
      rollNo: 103,
      name: 'Rohan Nair',
      guardianPhone: null,
      isPresent: true,
    ),
    const StudentModel(
      id: 'stu_04',
      rollNo: 104,
      name: 'Meera Krishnan',
      guardianPhone: '+91 97456 12340',
      isPresent: true,
    ),
    const StudentModel(
      id: 'stu_05',
      rollNo: 105,
      name: 'Kabir Verma',
      guardianPhone: '+91 96123 89012',
      isPresent: true,
    ),
    const StudentModel(
      id: 'stu_06',
      rollNo: 106,
      name: 'Ananya Iyer',
      guardianPhone: null,
      isPresent: true,
    ),
    const StudentModel(
      id: 'stu_07',
      rollNo: 107,
      name: 'Vivaan Reddy',
      guardianPhone: '+91 95890 34567',
      isPresent: true,
    ),
    const StudentModel(
      id: 'stu_08',
      rollNo: 108,
      name: 'Sneha Kulkarni',
      guardianPhone: '+91 94478 21098',
      isPresent: true,
    ),
    const StudentModel(
      id: 'stu_09',
      rollNo: 109,
      name: 'Ishaan Gupta',
      guardianPhone: null,
      isPresent: true,
    ),
    const StudentModel(
      id: 'stu_10',
      rollNo: 110,
      name: 'Priya Menon',
      guardianPhone: '+91 93654 78901',
      isPresent: true,
    ),
  ];

  @override
  List<StudentModel> getStudents() =>
      List<StudentModel>.unmodifiable(_students);

  @override
  List<StudentModel> toggleAttendance(String studentId) {
    final index = _students.indexWhere((student) => student.id == studentId);
    if (index != -1) {
      final current = _students[index];
      _students[index] = current.copyWith(isPresent: !current.isPresent);
    }
    return List<StudentModel>.unmodifiable(_students);
  }

  @override
  Future<void> saveAttendance(List<StudentModel> students) async {
    final prefs = await _prefsProvider();
    final encoded = jsonEncode(
      students.map((student) => student.toJson()).toList(growable: false),
    );
    final saved = await prefs.setString(attendanceStorageKey, encoded);
    if (!saved) {
      throw Exception('Failed to persist attendance locally.');
    }

    _students
      ..clear()
      ..addAll(students);
  }

  @override
  Future<List<StudentModel>> getSavedAttendance() async {
    try {
      final prefs = await _prefsProvider();
      final rawJson = prefs.getString(attendanceStorageKey);
      if (rawJson == null || rawJson.trim().isEmpty) {
        return getStudents();
      }

      final decoded = jsonDecode(rawJson);
      if (decoded is! List || decoded.isEmpty) {
        return getStudents();
      }

      final restored = <StudentModel>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) {
          return getStudents();
        }
        restored.add(StudentModel.fromJson(item));
      }

      _students
        ..clear()
        ..addAll(restored);
      return getStudents();
    } catch (_) {
      // Gracefully fall back to the default dataset if saved JSON is corrupted.
      return getStudents();
    }
  }
}
