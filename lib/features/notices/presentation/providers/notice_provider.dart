import 'package:flutter/foundation.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/notice.dart';
import '../../domain/usecases/get_notices.dart';

/// Loading status for school notices.
enum NoticeStatus {
  initial,
  loading,
  success,
  error,
}

/// State management provider for the Notices feature.
class NoticeProvider extends ChangeNotifier {
  final GetNotices _getNotices;

  NoticeStatus _status = NoticeStatus.initial;
  List<Notice> _notices = const [];
  String? _errorMessage;

  NoticeProvider({required GetNotices getNotices}) : _getNotices = getNotices;

  NoticeStatus get status => _status;
  List<Notice> get notices => _notices;
  String? get errorMessage => _errorMessage;

  /// Fetches school notices from the API and updates state accordingly.
  Future<void> fetchNotices() async {
    _status = NoticeStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _getNotices();
      _notices = List<Notice>.unmodifiable(result);
      _status = NoticeStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.userMessage;
      _status = NoticeStatus.error;
    } catch (_) {
      _errorMessage =
          'Unable to load school notices right now. Please try again.';
      _status = NoticeStatus.error;
    }

    notifyListeners();
  }
}
