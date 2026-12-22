import 'dart:async' show TimeoutException;
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';
import '../errors/failures.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _noInternet = AppFailure(
    'Check your internet connection and try again.',
    noInternet: true,
  );

  Future<dynamic> get(String path, [Map<String, String>? query]) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}$path')
          .replace(queryParameters: query);
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const AppFailure('The server could not complete your request.');
      }
      return jsonDecode(response.body);
    } on TimeoutException {
      throw _noInternet;
    } on SocketException {
      throw _noInternet;
    } on http.ClientException {
      throw _noInternet;
    } on AppFailure {
      rethrow;
    } catch (_) {
      throw const AppFailure('Something went wrong. Please try again.');
    }
  }
}
