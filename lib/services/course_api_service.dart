import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/course.dart';
import '../utils/error_handler.dart';
import 'course_data_source.dart';

class CourseApiService implements CourseDataSource {
  CourseApiService(this.baseUrl, {this.client});

  final String baseUrl;
  final http.Client? client;

  static const Duration _requestTimeout = Duration(seconds: 10);

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_requestTimeout);
    } catch (e) {
      logSafeError('CourseApiService', e);
      throw Exception(
        mapNetworkError(e, fallback: 'Gagal menghubungi server API'),
      );
    }
  }

  Future<http.Response> _get(Uri uri) {
    final httpClient = client;
    return _send(
      () => httpClient != null ? httpClient.get(uri) : http.get(uri),
    );
  }

  Future<http.Response> _post(Uri uri, Map<String, String> headers, String body) {
    final httpClient = client;
    return _send(
      () => httpClient != null
          ? httpClient.post(uri, headers: headers, body: body)
          : http.post(uri, headers: headers, body: body),
    );
  }

  Future<http.Response> _put(Uri uri, Map<String, String> headers, String body) {
    final httpClient = client;
    return _send(
      () => httpClient != null
          ? httpClient.put(uri, headers: headers, body: body)
          : http.put(uri, headers: headers, body: body),
    );
  }

  Future<http.Response> _delete(Uri uri) {
    final httpClient = client;
    return _send(
      () => httpClient != null ? httpClient.delete(uri) : http.delete(uri),
    );
  }

  @override
  Future<List<Course>> getCourses() async {
    final response = await _get(Uri.parse('$baseUrl/courses'));

    if (response.statusCode != 200) {
      throw Exception(
        mapHttpStatusError(
          response.statusCode,
          serverMessage: _extractServerMessage(response),
          fallback: 'Gagal mengambil course',
        ),
      );
    }

    try {
      final List data = jsonDecode(response.body) as List;
      return data
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      logSafeError('CourseApiService.getCourses.parse', e);
      throw Exception(
        mapNetworkError(e, fallback: 'Gagal memproses data course'),
      );
    }
  }

  @override
  Future<Course> createCourse(Course course) async {
    final response = await _post(
      Uri.parse('$baseUrl/courses'),
      {'Content-Type': 'application/json'},
      jsonEncode(course.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      try {
        return Course.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      } catch (e) {
        logSafeError('CourseApiService.createCourse.parse', e);
        throw Exception(
          mapNetworkError(e, fallback: 'Gagal memproses respons course baru'),
        );
      }
    }

    throw Exception(
      mapHttpStatusError(
        response.statusCode,
        serverMessage: _extractServerMessage(response),
        fallback: 'Gagal membuat course',
      ),
    );
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    final response = await _put(
      Uri.parse('$baseUrl/courses/$id'),
      {'Content-Type': 'application/json'},
      jsonEncode(course.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        mapHttpStatusError(
          response.statusCode,
          serverMessage: _extractServerMessage(response),
          fallback: 'Gagal memperbarui course',
        ),
      );
    }
  }

  @override
  Future<void> deleteCourse(int id) async {
    final response = await _delete(Uri.parse('$baseUrl/courses/$id'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        mapHttpStatusError(
          response.statusCode,
          serverMessage: _extractServerMessage(response),
          fallback: 'Gagal menghapus course',
        ),
      );
    }
  }

  String? _extractServerMessage(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['error'] is String) {
        return body['error'] as String;
      }
    } catch (_) {}
    return null;
  }
}
