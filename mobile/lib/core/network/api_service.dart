import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

// =========================
// API EXCEPTION
// =========================

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}

class ApiService {
  static const String _baseUrl = AppConstants.baseUrl;
  static const String _tokenKey = 'token';

  static const Duration _timeout = Duration(seconds: 20);

  // =========================
  // TOKEN MANAGEMENT
  // =========================

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // =========================
  // REQUEST HEADERS
  // =========================

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // =========================
  // RESPONSE HANDLER
  // =========================

  static dynamic _handleResponse(http.Response response) {
    dynamic body;

    try {
      body = response.body.isNotEmpty
          ? jsonDecode(utf8.decode(response.bodyBytes))
          : null;
    } catch (_) {
      throw ApiException(
        statusCode: response.statusCode,
        message:
            'Server returned an invalid response '
            '(${response.statusCode})',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    final message = body is Map ? body['message'] : null;

    throw ApiException(
      statusCode: response.statusCode,
      message: message?.toString() ?? 'Server error (${response.statusCode})',
    );
  }

  // =========================
  // GET
  // =========================

  static Future<dynamic> get(String endpoint) async {
    final response = await http
        .get(Uri.parse('$_baseUrl$endpoint'), headers: await _headers())
        .timeout(_timeout);

    return _handleResponse(response);
  }

  // =========================
  // POST
  // =========================

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // =========================
  // PUT
  // =========================

  static Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // =========================
  // PATCH
  // =========================

  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // =========================
  // DELETE
  // =========================

  static Future<dynamic> delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }

  // =========================
  // MEDIA TYPE
  // =========================

  static MediaType _getMediaType(String fileName, String? mimeType) {
    if (mimeType != null && mimeType.startsWith('image/')) {
      return MediaType.parse(mimeType);
    }

    final extension = fileName.toLowerCase().split('.').last;

    switch (extension) {
      case 'png':
        return MediaType('image', 'png');

      case 'webp':
        return MediaType('image', 'webp');

      case 'gif':
        return MediaType('image', 'gif');

      case 'jpg':
      case 'jpeg':
      default:
        return MediaType('image', 'jpeg');
    }
  }

  // =========================
  // MULTIPART REQUEST
  // =========================

  static Future<dynamic> _multipart(
    String method,
    String endpoint, {
    required Map<String, String> fields,
    required String fieldName,
    Uint8List? photoBytes,
    String? fileName,
    String? mimeType,
  }) async {
    final token = await getToken();

    final request = http.MultipartRequest(
      method,
      Uri.parse('$_baseUrl$endpoint'),
    );

    request.headers.addAll({
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });

    request.fields.addAll(fields);

    if (photoBytes != null && fileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          fieldName,
          photoBytes,
          filename: fileName,
          contentType: _getMediaType(fileName, mimeType),
        ),
      );
    }

    final streamedResponse = await request.send();

    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  // =========================
  // POST MULTIPART
  // =========================

  static Future<dynamic> postMultipart(
    String endpoint, {
    required Map<String, String> fields,
    required String fieldName,
    required Uint8List photoBytes,
    required String fileName,
    String? mimeType,
  }) async {
    return _multipart(
      'POST',
      endpoint,
      fields: fields,
      fieldName: fieldName,
      photoBytes: photoBytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  // =========================
  // PUT MULTIPART
  // =========================

  static Future<dynamic> putMultipart(
    String endpoint, {
    required Map<String, String> fields,
    required String fieldName,
    Uint8List? photoBytes,
    String? fileName,
    String? mimeType,
  }) async {
    return _multipart(
      'PUT',
      endpoint,
      fields: fields,
      fieldName: fieldName,
      photoBytes: photoBytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  // =========================
  // PATCH MULTIPART
  // =========================

  static Future<dynamic> patchMultipart(
    String endpoint, {
    required Map<String, String> fields,
    required String fieldName,
    required Uint8List photoBytes,
    required String fileName,
    String? mimeType,
  }) async {
    return _multipart(
      'PATCH',
      endpoint,
      fields: fields,
      fieldName: fieldName,
      photoBytes: photoBytes,
      fileName: fileName,
      mimeType: mimeType,
    );
  }

  // =========================
  // DOWNLOAD PDF
  // =========================

  static Future<Uint8List> downloadPdf(String endpoint) async {
    final token = await getToken();

    final response = await http.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: {
        'Accept': 'application/pdf',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final contentType = response.headers['content-type'] ?? '';

      if (!contentType.contains('application/pdf')) {
        throw const ApiException(
          statusCode: 200,
          message: 'Response is not a PDF file',
        );
      }

      return response.bodyBytes;
    }

    return _handleResponse(response);
  }
}
