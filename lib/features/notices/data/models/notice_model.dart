import '../../domain/entities/notice.dart';

/// Data-layer model for [Notice] with JSON serialization.
class NoticeModel extends Notice {
  const NoticeModel({
    required super.id,
    required super.title,
    required super.body,
  });

  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    return NoticeModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
    };
  }
}
