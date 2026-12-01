import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/env.dart';
import '../guest/sign_in_required.dart';
import '../storage/secure_storage.dart';
import '../app_version_headers.dart';
import '../l10n/app_language.dart';

/// The App language header: only when the app runs in a language other than
/// English, so English requests (and every request while the switch is off)
/// carry nothing new. The server answers genre, stat and other world text in
/// this language.
@visibleForTesting
Map<String, String> appLanguageHeader(String code) => {
  if (code != 'en') 'X-App-Language': code,
};

class ApiClient {
  static final _client = http.Client();

  static Future<Map<String, String>> _headers({bool json = true}) async {
    final token = await SecureStore.getToken();
    return {
      if (json) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      ...AppVersionHeaders.current,
      ...appLanguageHeader(appLanguage.locale.languageCode),
    };
  }

  static Future<dynamic> get(String path) async {
    final response = await _client.get(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: await _headers(),
    );
    return _handleResponse(response);
  }

  static Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    final response = await _client.post(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: await _headers(),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  /// Uploads a selected image without forcing a lossy client-side re-encode.
  /// The API validates and losslessly normalizes the bytes before returning its
  /// CDN URL, so every caller renders it through the normal image cache.
  static Future<dynamic> postImage(
    String path, {
    required Uint8List bytes,
    required String filename,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
    );
    request.headers.addAll(await _headers(json: false));
    request.files.add(
      http.MultipartFile.fromBytes('image', bytes, filename: filename),
    );
    final response = await http.Response.fromStream(await request.send());
    return _handleResponse(response);
  }

  static Future<dynamic> put(String path, {Map<String, dynamic>? body}) async {
    final response = await _client.put(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: await _headers(),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  static Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _client.patch(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: await _headers(),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  static Future<dynamic> delete(String path) async {
    final response = await _client.delete(
      Uri.parse('${AppConfig.apiBaseUrl}$path'),
      headers: await _headers(),
    );
    return _handleResponse(response);
  }

  @visibleForTesting
  static dynamic parseResponse(http.Response response) =>
      _handleResponse(response);

  static dynamic _handleResponse(http.Response response) {
    final ok = response.statusCode >= 200 && response.statusCode < 300;

    dynamic body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      // Not every response on this socket is ours. A proxy timing out, a
      // gateway error page, or a truncated body all arrive as text that is not
      // JSON, and decoding it used to throw a FormatException carrying that
      // text — which callers then rendered to the player.
      if (ok) rethrow;
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Unknown error',
      );
    }

    if (ok) return body;

    // A non-2xx body is not guaranteed to be a JSON object either.
    final error = body is Map ? body['error'] : null;
    final code = body is Map ? body['code'] : null;
    final retryAfter = body is Map ? body['retryAfter'] : null;
    // One place for every call site: a guest who is refused for want of an
    // account is asked to sign in, and the call still fails as it always did.
    if (response.statusCode == 403 && code == 'sign_in_required') {
      SignInRequired.raise();
    }
    throw ApiException(
      statusCode: response.statusCode,
      message: error?.toString() ?? 'Unknown error',
      code: code is String ? code : null,
      retryAfter: retryAfter is num ? retryAfter.toInt() : null,
      details: body is Map ? Map<String, dynamic>.from(body) : null,
    );
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  /// Machine-readable reason (`code_locked`, `send_limited`, ...) when the
  /// server gave one. Callers decide from this, never from [message].
  final String? code;

  /// Seconds until the action may be tried again, when the server said so.
  final int? retryAfter;

  /// The whole decoded body when the server sent a JSON object. Refusals
  /// carry their specifics beside `error` (`paths` of the lines a check
  /// refused, `status`/`resets_at` of a spent allowance); null when the body
  /// was not an object.
  final Map<String, dynamic>? details;

  ApiException({
    required this.statusCode,
    required this.message,
    this.code,
    this.retryAfter,
    this.details,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}
