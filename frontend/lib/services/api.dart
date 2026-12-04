import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Error API dengan pesan siap tampil dan error per-field dari backend.
/// Bentuk respons backend: { success, message, data }; validasi 400 berisi
/// data: [{ field, message }]. Sumber: docs/DESIGN.md §4.5.
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  bool get isUnauthorized => statusCode == 401;
  bool get isConflict => statusCode == 409;

  @override
  String toString() => message;
}

class ApiService {
  static const String _tokenKey = 'token';
  static const Duration _timeout = Duration(seconds: 15);
  static String? _envBaseUrl;

  /// Memuat `API_BASE_URL` dari asset `.env` saat startup (`main()`).
  /// Sumber: https://api.flutter.dev/flutter/services/rootBundle.html
  static Future<void> loadEnv({AssetBundle? bundle}) async {
    try {
      final raw = await (bundle ?? rootBundle).loadString('.env');
      final parsed = parseEnvApiBaseUrl(raw);
      if (parsed != null) {
        _envBaseUrl = parsed;
      }
    } catch (_) {
      // Tetap gunakan --dart-define atau fallback lokal jika .env tidak tersedia.
    }
  }

  /// Mengekstrak dan menormalisasi `API_BASE_URL` dari isi file `.env`.
  @visibleForTesting
  static String? parseEnvApiBaseUrl(String content) {
    for (final line in content.split(RegExp(r'\r?\n'))) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final eqIndex = trimmed.indexOf('=');
      if (eqIndex <= 0) continue;

      final key = trimmed.substring(0, eqIndex).trim();
      if (key != 'API_BASE_URL') continue;

      var value = trimmed.substring(eqIndex + 1).trim();
      if (value.length >= 2 &&
          ((value.startsWith('"') && value.endsWith('"')) ||
              (value.startsWith("'") && value.endsWith("'")))) {
        value = value.substring(1, value.length - 1).trim();
      }
      final normalized = normalizeBaseUrl(value);
      return normalized.isEmpty ? null : normalized;
    }
    return null;
  }

  /// Menghapus trailing slash dan memastikan path berakhir dengan `/api`
  /// agar sesuai dengan mount route Express (`/api/auth`, `/api/cakes`, dll.).
  @visibleForTesting
  static String normalizeBaseUrl(String raw) {
    var url = raw.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (url.isEmpty) return '';
    return url.endsWith('/api') ? url : '$url/api';
  }

  @visibleForTesting
  static void resetEnvForTest() {
    _envBaseUrl = null;
  }

  /// Urutan prioritas:
  /// 1. `--dart-define=API_BASE_URL=...`
  /// 2. `API_BASE_URL` di `frontend/.env`
  /// 3. Fallback lokal (`10.2.10.7:5000/api` di Android, `localhost:5000/api` lainnya)
  static String get baseUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) {
      final normalized = normalizeBaseUrl(configured);
      if (normalized.isNotEmpty) return normalized;
    }
    if (_envBaseUrl != null && _envBaseUrl!.isNotEmpty) {
      return _envBaseUrl!;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.2.10.7:5000/api';
    }
    return 'http://localhost:5000/api';
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<dynamic> get(String endpoint) {
    return _request(() async {
      return http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _headers(),
      );
    });
  }

  static Future<dynamic> post(String endpoint, Map<String, dynamic> data) {
    return _request(() async {
      return http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _headers(),
        body: jsonEncode(data),
      );
    });
  }

  static Future<dynamic> put(String endpoint, Map<String, dynamic> data) {
    return _request(() async {
      return http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _headers(),
        body: jsonEncode(data),
      );
    });
  }

  static Future<dynamic> delete(String endpoint) {
    return _request(() async {
      return http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: await _headers(),
      );
    });
  }

  static Future<dynamic> uploadMultipart(
    String endpoint, {
    required Uint8List fileBytes,
    required String fieldName,
    required String filename,
  }) async {
    final token = await getToken();
    final uri = Uri.parse('$baseUrl$endpoint');
    final request = http.MultipartRequest('POST', uri);

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';

    // MultipartFile.fromBytes default contentType adalah application/octet-stream,
    // jadi deteksi MIME asli agar backend bisa menerima semua format gambar.
    // Sumber: https://pub.dev/documentation/http/latest/http/MultipartFile/MultipartFile.fromBytes.html
    // Sumber: https://pub.dev/documentation/mime/latest/mime/lookupMimeType.html
    final contentType =
        lookupMimeType(filename, headerBytes: fileBytes) ??
        'application/octet-stream';

    request.files.add(
      http.MultipartFile.fromBytes(
        fieldName,
        fileBytes,
        filename: filename,
        contentType: http.MediaType.parse(contentType),
      ),
    );

    try {
      final streamedResponse = await request.send().timeout(_timeout);
      final response = await http.Response.fromStream(streamedResponse);

      final decoded = _decodeBody(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded is Map<String, dynamic> ? decoded['data'] : null;
      }

      final body = decoded is Map<String, dynamic> ? decoded : const {};
      throw ApiException(
        body['message'] as String? ?? 'Gagal mengunggah file. Coba lagi.',
        statusCode: response.statusCode,
        fieldErrors: _readFieldErrors(body['data']),
      );
    } on TimeoutException {
      throw const ApiException(
        'Koneksi terlalu lama. Periksa internet lalu coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Koneksi terputus. Periksa internet lalu coba lagi.',
      );
    }
  }

  static Future<dynamic> _request(Future<http.Response> Function() send) async {
    late final http.Response response;
    try {
      response = await send().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(
        'Koneksi terlalu lama. Periksa internet lalu coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Koneksi terputus. Periksa internet lalu coba lagi.',
      );
    }

    final decoded = _decodeBody(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded is Map<String, dynamic> ? decoded['data'] : null;
    }

    final body = decoded is Map<String, dynamic> ? decoded : const {};
    throw ApiException(
      body['message'] as String? ?? 'Terjadi kesalahan. Coba lagi.',
      statusCode: response.statusCode,
      fieldErrors: _readFieldErrors(body['data']),
    );
  }

  static dynamic _decodeBody(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  static Map<String, String> _readFieldErrors(dynamic data) {
    if (data is! List) return const {};
    final errors = <String, String>{};
    for (final item in data) {
      if (item is Map && item['field'] is String && item['message'] is String) {
        errors[item['field'] as String] = item['message'] as String;
      }
    }
    return errors;
  }
}
