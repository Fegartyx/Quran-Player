import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../../core/utils/exceptions.dart';
import '../models/reciter.dart';
import '../models/surah.dart';

/// Talks to the AlQuran.Cloud REST API.
///
/// This is the only class that knows about `http`, JSON envelopes and status
/// codes. It translates everything into typed models or [AppException]s.
class QuranRemoteDataSource {
  QuranRemoteDataSource({http.Client? client, this.timeout = const Duration(seconds: 15)})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  /// Fetches all 114 surahs.
  Future<List<Surah>> fetchSurahs() async {
    final body = await _getJson(ApiConstants.surahListEndpoint);
    final data = body['data'];
    if (data is! List) throw const ParsingException();
    return data
        .whereType<Map<String, dynamic>>()
        .map(Surah.fromJson)
        .toList(growable: false);
  }

  /// Fetches audio editions and keeps only Arabic recitations of the full
  /// Quran — those are the ones that have full-surah audio on the CDN.
  Future<List<Reciter>> fetchReciters() async {
    final body = await _getJson(ApiConstants.audioEditionsEndpoint);
    final data = body['data'];
    if (data is! List) throw const ParsingException();
    return data
        .whereType<Map<String, dynamic>>()
        .where((e) => e['language'] == 'ar')
        .map(Reciter.fromJson)
        .toList(growable: false);
  }

  /// Performs a GET, validates the HTTP + API status, and returns the decoded
  /// JSON envelope as a map. Centralises error handling for both endpoints.
  Future<Map<String, dynamic>> _getJson(String url) async {
    final http.Response response;
    try {
      response = await _client.get(Uri.parse(url)).timeout(timeout);
    } on SocketException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException('Request timed out.');
    }

    if (response.statusCode != 200) {
      throw ServerException('HTTP ${response.statusCode}.');
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) throw const ParsingException();
      // AlQuran.Cloud wraps every payload in {code, status, data}.
      if (decoded['code'] != 200) {
        throw ServerException('API status ${decoded['code']}.');
      }
      return decoded;
    } on FormatException {
      throw const ParsingException();
    }
  }

  void dispose() => _client.close();
}
