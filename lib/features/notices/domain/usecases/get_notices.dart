import '../entities/notice.dart';
import '../repositories/notice_repository.dart';

class GetNotices {
  final NoticeRepository _repository;

  const GetNotices(this._repository);

  Future<List<Notice>> call() => _repository.getNotices();
}
