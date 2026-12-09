import '../entities/notice.dart';

abstract class NoticeRepository {
  Future<List<Notice>> getNotices();
}
