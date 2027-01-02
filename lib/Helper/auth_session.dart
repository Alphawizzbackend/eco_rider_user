import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../Api services/api_services/apiConstants.dart';
import '../Api services/api_services/apiStrings.dart';
import 'test_otp.dart';

/// The login token of the customer. The server uses it to know whose account
/// may be read or changed. It is kept in the secure storage of the phone.
class AuthSession {
  static const _storage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true));
  static const _key = 'customer_token';

  static String? _token;
  static String? get token => _token;

  /// Opens the login page with a message. Set in main.dart.
  static void Function(String message)? onEnded;

  static Future<void> load() async {
    try {
      _token = await _storage.read(key: _key);
    } catch (_) {
      // For example after a restore on a new phone: the old key cannot be read.
      _token = null;
      try {
        await _storage.deleteAll();
      } catch (_) {}
    }
  }

  static Future<void> save(String token) async {
    _token = token;
    try {
      await _storage.write(key: _key, value: token);
    } catch (e) {
      // The login still works until the app is closed.
      debugPrint('token not stored: ${e.runtimeType}');
    }
  }

  static Future<void> clear() async {
    _token = null;
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }

  /// Ends the login on the server and on this phone. Works offline too.
  static Future<void> logout() async {
    if (_token != null) {
      try {
        await http
            .post(logoutUrl, body: {}).timeout(const Duration(seconds: 5));
      } catch (_) {}
    }
    await clear();
  }

  /// The server does not accept [usedToken] any more.
  static Future<void> _ended(String usedToken, String message) async {
    if (_token != usedToken) return; // already logged out, or logged in again
    await clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    onEnded?.call(message);
  }
}

/// Adds the login token to every request to our own server, and only there.
/// main.dart makes this the client of all http calls in the app.
class AuthClient extends http.BaseClient {
  AuthClient(this._inner);

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (TestOtp.enabled && request.url.toString().startsWith(serverRoot)) {
      request.headers['X-Test-Otp-Key'] = TestOtp.key;
    }
    final token = AuthSession.token;
    if (token == null || !request.url.toString().startsWith(serverRoot)) {
      return _inner.send(request);
    }
    request.headers['Authorization'] = 'Bearer $token';

    final response = await _inner.send(request);
    if (response.statusCode != 401) return response;

    final bytes = await response.stream.toBytes();
    try {
      final data = jsonDecode(utf8.decode(bytes));
      if (data is Map && data['auth_error'] != null) {
        await AuthSession._ended(token, data['message'].toString());
      }
    } on FormatException {
      // Not an answer of our API: leave it to the caller.
    }
    return http.StreamedResponse(
        http.ByteStream.fromBytes(bytes), response.statusCode,
        contentLength: bytes.length,
        request: response.request,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        reasonPhrase: response.reasonPhrase);
  }

  @override
  void close() => _inner.close();
}

/// The same rules as on the server.
String? passwordError(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Please enter a password';
  if (password.length < 8) return 'Use at least 8 characters';
  if (utf8.encode(password).length > 72) return 'This password is too long';
  if (!RegExp('[A-Za-z]').hasMatch(password) ||
      !RegExp('[0-9]').hasMatch(password)) {
    return 'Use at least one letter and one number';
  }
  return null;
}
