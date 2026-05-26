import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);
  @override
  String toString() => message;
}

class ApiClient {
  final String baseUrl;
  ApiClient({this.baseUrl = ApiConfig.baseUrl});

  Future<Map<String, String>> _headers({bool jsonBody = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      if (jsonBody) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final url = '$baseUrl$cleanPath';
    return Uri.parse(url).replace(
      queryParameters: query == null
          ? null
          : query.map((key, value) => MapEntry(key, value?.toString() ?? '')),
    );
  }

  dynamic _decode(http.Response response) {
    dynamic decoded;
    try {
      decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    } catch (_) {
      decoded = {'error': response.body};
    }

    final isErrorStatus = response.statusCode < 200 || response.statusCode >= 300;
    final isErrorBody = decoded is Map && decoded['success'] == false;

    if (isErrorStatus || isErrorBody) {
      final msg = decoded is Map
          ? (decoded['message'] ?? decoded['error'] ?? decoded['detail'] ?? 'Request failed')
          : 'Request failed';
      throw ApiException(msg.toString(), response.statusCode);
    }

    // Backend returns { success: true, ...payload }.
    return decoded;
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    try {
      final response = await http
          .get(_uri(path, query), headers: await _headers())
          .timeout(ApiConfig.timeout);
      return _decode(response);
    } on TimeoutException {
      throw ApiException('Network timeout. Please try again.');
    }
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(_uri(path), headers: await _headers(), body: jsonEncode(body))
          .timeout(ApiConfig.timeout);
      return _decode(response);
    } on TimeoutException {
      throw ApiException('Network timeout. Please try again.');
    }
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .put(_uri(path), headers: await _headers(), body: jsonEncode(body))
          .timeout(ApiConfig.timeout);
      return _decode(response);
    } on TimeoutException {
      throw ApiException('Network timeout. Please try again.');
    }
  }

  Future<dynamic> patch(String path, Map<String, dynamic> body) async {
    try {
      final response = await http
          .patch(_uri(path), headers: await _headers(), body: jsonEncode(body))
          .timeout(ApiConfig.timeout);
      return _decode(response);
    } on TimeoutException {
      throw ApiException('Network timeout. Please try again.');
    }
  }

  Future<dynamic> delete(String path) async {
    try {
      final response = await http
          .delete(_uri(path), headers: await _headers())
          .timeout(ApiConfig.timeout);
      return _decode(response);
    } on TimeoutException {
      throw ApiException('Network timeout. Please try again.');
    }
  }

  Future<dynamic> multipart(
    String path, {
    required Map<String, String> fields,
    required List<http.MultipartFile> files,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _uri(path));
      request.headers.addAll(await _headers(jsonBody: false));
      request.fields.addAll(fields);
      request.files.addAll(files);
      final streamed = await request.send().timeout(ApiConfig.timeout);
      return _decode(await http.Response.fromStream(streamed));
    } on TimeoutException {
      throw ApiException('Upload timeout. Please try again.');
    }
  }
}
