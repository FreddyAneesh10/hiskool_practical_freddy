/// Domain entity representing a student in the attendance system.
class Student {
  final String id;
  final int rollNo;
  final String name;
  final String? guardianPhone;
  final bool isPresent;

  const Student({
    required this.id,
    required this.rollNo,
    required this.name,
    this.guardianPhone,
    this.isPresent = true,
  });

  /// Returns a copy of this student with the specified fields replaced.
  Student copyWith({
    String? id,
    int? rollNo,
    String? name,
    String? guardianPhone,
    bool? isPresent,
  }) {
    return Student(
      id: id ?? this.id,
      rollNo: rollNo ?? this.rollNo,
      name: name ?? this.name,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      isPresent: isPresent ?? this.isPresent,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Student &&
        other.id == id &&
        other.rollNo == rollNo &&
        other.name == name &&
        other.guardianPhone == guardianPhone &&
        other.isPresent == isPresent;
  }

  @override
  int get hashCode => Object.hash(id, rollNo, name, guardianPhone, isPresent);
}
