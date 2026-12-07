import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

// ========================================
// API EXCEPTION
// ========================================

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({required this.statusCode, required this.message});

  @override
  String toString() => message;
}

// ========================================
// API SERVICE
// ========================================

class ApiService {
  ApiService._();

  static const String _baseUrl = AppConstants.baseUrl;
  static const String _tokenKey = 'token';

  static const Duration _timeout = Duration(seconds: 30);

  static const Duration _uploadTimeout = Duration(seconds: 90);

  static const Duration _downloadTimeout = Duration(seconds: 60);

  // ========================================
  // TOKEN MANAGEMENT
  // ========================================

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

  // ========================================
  // REQUEST HEADERS
  // ========================================

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',

      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // ========================================
  // NETWORK REQUEST
  // ========================================

  static Future<T> _execute<T>(
    Future<T> Function() request, {
    Duration timeout = _timeout,
    bool isMutation = false,
  }) async {
    try {
      return await request().timeout(timeout);
    } on TimeoutException {
      throw ApiException(
        statusCode: 408,

        message: isMutation
            ? 'The request timed out. '
                  'Please check whether the operation '
                  'was completed before retrying.'
            : 'Connection timed out. '
                  'Please try again.',
      );
    } on http.ClientException {
      throw ApiException(
        statusCode: 0,

        message: isMutation
            ? 'Unable to confirm the operation. '
                  'Check your internet connection and '
                  'refresh the data before retrying.'
            : 'Unable to connect to the server. '
                  'Please check your internet connection.',
      );
    }
  }

  // ========================================
  // RESPONSE HANDLER
  // ========================================

  static dynamic _handleResponse(http.Response response) {
    dynamic body;

    try {
      body = response.bodyBytes.isNotEmpty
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

  // ========================================
  // GET
  // ========================================

  static Future<dynamic> get(String endpoint) async {
    final headers = await _headers();

    final response = await _execute(
      () => http.get(Uri.parse('$_baseUrl$endpoint'), headers: headers),
    );

    return _handleResponse(response);
  }

  // ========================================
  // POST
  // ========================================

  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final headers = await _headers();

    final response = await _execute(
      () => http.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      ),

      isMutation: true,
    );

    return _handleResponse(response);
  }

  // ========================================
  // PUT
  // ========================================

  static Future<dynamic> put(String endpoint, Map<String, dynamic> data) async {
    final headers = await _headers();

    final response = await _execute(
      () => http.put(
        Uri.parse('$_baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      ),

      isMutation: true,
    );

    return _handleResponse(response);
  }

  // ========================================
  // PATCH
  // ========================================

  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final headers = await _headers();

    final response = await _execute(
      () => http.patch(
        Uri.parse('$_baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      ),

      isMutation: true,
    );

    return _handleResponse(response);
  }

  // ========================================
  // DELETE
  // ========================================

  static Future<dynamic> delete(String endpoint) async {
    final headers = await _headers();

    final response = await _execute(
      () => http.delete(Uri.parse('$_baseUrl$endpoint'), headers: headers),

      isMutation: true,
    );

    return _handleResponse(response);
  }

  // ========================================
  // MEDIA TYPE
  // ========================================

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

  // ========================================
  // MULTIPART REQUEST
  // ========================================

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

      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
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

    final client = http.Client();

    try {
      final response = await _execute(
        () async {
          final streamedResponse = await client.send(request);

          return http.Response.fromStream(streamedResponse);
        },

        timeout: _uploadTimeout,
        isMutation: true,
      );

      return _handleResponse(response);
    } finally {
      client.close();
    }
  }

  // ========================================
  // POST MULTIPART
  // ========================================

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

  // ========================================
  // PUT MULTIPART
  // ========================================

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

  // ========================================
  // PATCH MULTIPART
  // ========================================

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

  // ========================================
  // DOWNLOAD PDF
  // ========================================

  static Future<Uint8List> downloadPdf(String endpoint) async {
    final token = await getToken();

    final response = await _execute(
      () => http.get(
        Uri.parse('$_baseUrl$endpoint'),

        headers: {
          'Accept': 'application/pdf',

          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),

      timeout: _downloadTimeout,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final contentType = response.headers['content-type'] ?? '';

      if (!contentType.toLowerCase().contains('application/pdf')) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Response is not a PDF file',
        );
      }

      if (response.bodyBytes.isEmpty) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'The PDF file is empty',
        );
      }

      return response.bodyBytes;
    }

    _handleResponse(response);

    throw ApiException(
      statusCode: response.statusCode,
      message: 'Failed to download PDF',
    );
  }
}
