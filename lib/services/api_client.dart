import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/certification.dart';
import 'package:myportofolio_mobile/models/project.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = Uri.parse(baseUrl ?? apiBaseUrl);

  final http.Client _client;
  final Uri _baseUrl;

  void close() => _client.close();

  Future<http.Response> _request(
    String method,
    String path, {
    required int expectedCode,
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final request = http.Request(method, _baseUrl.resolve('/api/v1/$path/'))
      ..followRedirects = false
      ..headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Token $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=UTF-8';
      request.body = jsonEncode(body);
    }
    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException('Could not connect to the server.');
    }
    if (response.statusCode != expectedCode) {
      final message = switch (response.statusCode) {
        400 =>
          'The server rejected the submitted data. Please review your input.',
        401 => 'Your session has expired. Please sign in again.',
        403 => 'You do not have permission to perform this action.',
        _ => 'Request failed (${response.statusCode}). Please try again.',
      };
      throw ApiException(message, statusCode: response.statusCode);
    }
    return response;
  }

  T _decode<T>(http.Response response, T Function(Object? json) parse) {
    try {
      return parse(jsonDecode(utf8.decode(response.bodyBytes)));
    } on FormatException {
      throw const ApiException('The server returned an unreadable response.');
    } on TypeError {
      throw const ApiException(
        'The server returned an unexpected data structure.',
      );
    }
  }

  Future<List<Project>> getProjects() async {
    final response = await _request('GET', 'projects', expectedCode: 200);
    return _decode(
      response,
      (json) => (json as List<dynamic>)
          .map((item) => Project.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Project> createProject(
    Project project, {
    required String token,
  }) async {
    final response = await _request(
      'POST',
      'projects',
      expectedCode: 201,
      token: token,
      body: project.toJson(),
    );
    return _decode(
      response,
      (json) => Project.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<List<Certification>> getCertifications() async {
    final response = await _request('GET', 'certifications', expectedCode: 200);
    return _decode(
      response,
      (json) => (json as List<dynamic>)
          .map((item) => Certification.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<Certification> createCertification(
    Certification certification, {
    required String token,
  }) async {
    final response = await _request(
      'POST',
      'certifications',
      expectedCode: 201,
      token: token,
      body: certification.toJson(),
    );
    return _decode(
      response,
      (json) => Certification.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<String> obtainToken(String username, String password) async {
    final http.Response response;
    try {
      response = await _request(
        'POST',
        'auth/token',
        expectedCode: 200,
        body: {'username': username, 'password': password},
      );
    } on ApiException catch (error) {
      if (error.statusCode == 400) {
        throw const ApiException(
          'Invalid username or password.',
          statusCode: 400,
        );
      }
      rethrow;
    }
    return _decode(response, (json) {
      final token = (json as Map<String, dynamic>)['token'] as String?;
      if (token == null || token.isEmpty) throw const FormatException();
      return token;
    });
  }

  Future<void> logout(String token) async {
    await _request('POST', 'auth/logout', expectedCode: 204, token: token);
  }
}
