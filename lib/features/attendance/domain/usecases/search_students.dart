import '../entities/student.dart';

class SearchStudents {
  const SearchStudents();

  List<Student> call(List<Student> students, String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return List<Student>.unmodifiable(students);
    }

    return List<Student>.unmodifiable(
      students.where((student) {
        final nameMatches = student.name.toLowerCase().contains(
          normalizedQuery,
        );
        final rollMatches = student.rollNo.toString().contains(normalizedQuery);
        return nameMatches || rollMatches;
      }),
    );
  }
}
