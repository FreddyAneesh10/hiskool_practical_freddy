import '../entities/notice.dart';
import '../repositories/notice_repository.dart';

/// Use case for retrieving school notices.
class GetNotices {
  final NoticeRepository _repository;

  const GetNotices(this._repository);

  Future<List<Notice>> call() => _repository.getNotices();
}
