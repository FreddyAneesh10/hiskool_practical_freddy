import '../../domain/entities/student.dart';

/// Data-layer model for [Student] with serialization and entity mapping.
class StudentModel extends Student {
  const StudentModel({
    required super.id,
    required super.rollNo,
    required super.name,
    super.guardianPhone,
    super.isPresent = true,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] as String,
      rollNo: json['rollNo'] as int,
      name: json['name'] as String,
      guardianPhone: json['guardianPhone'] as String?,
      isPresent: json['isPresent'] as bool? ?? true,
    );
  }

  factory StudentModel.fromEntity(Student student) {
    return StudentModel(
      id: student.id,
      rollNo: student.rollNo,
      name: student.name,
      guardianPhone: student.guardianPhone,
      isPresent: student.isPresent,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rollNo': rollNo,
      'name': name,
      'guardianPhone': guardianPhone,
      'isPresent': isPresent,
    };
  }

  Student toEntity() {
    return Student(
      id: id,
      rollNo: rollNo,
      name: name,
      guardianPhone: guardianPhone,
      isPresent: isPresent,
    );
  }

  @override
  StudentModel copyWith({
    String? id,
    int? rollNo,
    String? name,
    String? guardianPhone,
    bool? isPresent,
  }) {
    return StudentModel(
      id: id ?? this.id,
      rollNo: rollNo ?? this.rollNo,
      name: name ?? this.name,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      isPresent: isPresent ?? this.isPresent,
    );
  }
}
