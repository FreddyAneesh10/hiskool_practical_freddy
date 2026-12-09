import '../models/student_model.dart';

/// Contract for local student attendance storage.
abstract class StudentLocalDataSource {
  /// Returns all stored students.
  List<StudentModel> getStudents();

  /// Toggles the attendance status of the student matching [studentId]
  /// and returns the updated student list.
  List<StudentModel> toggleAttendance(String studentId);
}

/// In-memory local data source seeded with dummy student records.
class StudentLocalDataSourceImpl implements StudentLocalDataSource {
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
  List<StudentModel> getStudents() => List<StudentModel>.unmodifiable(_students);

  @override
  List<StudentModel> toggleAttendance(String studentId) {
    final index = _students.indexWhere((student) => student.id == studentId);
    if (index != -1) {
      final current = _students[index];
      _students[index] = current.copyWith(isPresent: !current.isPresent);
    }
    return List<StudentModel>.unmodifiable(_students);
  }
}
