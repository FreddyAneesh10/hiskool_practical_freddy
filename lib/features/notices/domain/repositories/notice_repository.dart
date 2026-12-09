import '../entities/notice.dart';

/// Contract for fetching school notices.
abstract class NoticeRepository {
  Future<List<Notice>> getNotices();
}
