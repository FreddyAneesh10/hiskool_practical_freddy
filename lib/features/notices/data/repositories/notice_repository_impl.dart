import '../../domain/entities/notice.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_remote_datasource.dart';

/// Concrete implementation of [NoticeRepository] backed by [NoticeRemoteDataSource].
class NoticeRepositoryImpl implements NoticeRepository {
  final NoticeRemoteDataSource _remoteDataSource;

  const NoticeRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Notice>> getNotices() => _remoteDataSource.fetchNotices();
}
