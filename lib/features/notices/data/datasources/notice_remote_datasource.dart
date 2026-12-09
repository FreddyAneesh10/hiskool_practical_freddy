import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/network/api_exception.dart';
import '../models/notice_model.dart';

/// Contract for fetching notices from a remote API.
abstract class NoticeRemoteDataSource {
  Future<List<NoticeModel>> fetchNotices();
}

/// Remote data source that fetches notices from JSONPlaceholder.
class NoticeRemoteDataSourceImpl implements NoticeRemoteDataSource {
  static const String _noticesUrl =
      'https://jsonplaceholder.typicode.com/posts?_limit=6';

  final http.Client _client;

  NoticeRemoteDataSourceImpl({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<List<NoticeModel>> fetchNotices() async {
    try {
      final response = await _client
          .get(Uri.parse(_noticesUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw const ApiException(
          'Unable to load school notices right now. Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const ApiException(
          'Received an unexpected response from the server.',
        );
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(NoticeModel.fromJson)
          .toList(growable: false);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'No internet connection. Please check your network and try again.',
      );
    } on TimeoutException {
      throw const ApiException(
        'The request timed out. Please check your connection and retry.',
      );
    } on FormatException {
      throw const ApiException(
        'Unable to process the notices data. Please try again later.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Network error occurred while loading notices. Please retry.',
      );
    } catch (_) {
      throw const ApiException(
        'Something went wrong while loading notices. Please try again.',
      );
    }
  }
}
