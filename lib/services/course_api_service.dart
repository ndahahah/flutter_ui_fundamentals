import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/course.dart';
import 'course_data_source.dart';

class CourseApiService implements CourseDataSource {
  CourseApiService(this.baseUrl);

  final String baseUrl;

  @override
  Future<List<Course>> getCourses() async {
    final response = await http
        .get(Uri.parse('$baseUrl/courses'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil course (HTTP ${response.statusCode})');
    }

    final List data = jsonDecode(response.body) as List;
    return data
        .map((e) => Course.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Course> createCourse(Course course) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/courses'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(course.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Course.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    throw Exception(_errorMessage(response, 'Gagal membuat course'));
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/courses/$id'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(course.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_errorMessage(response, 'Gagal memperbarui course'));
    }
  }

  @override
  Future<void> deleteCourse(int id) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/courses/$id'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_errorMessage(response, 'Gagal menghapus course'));
    }
  }

  String _errorMessage(http.Response response, String fallback) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['error'] is String) {
        return body['error'] as String;
      }
    } catch (_) {}
    return '$fallback (HTTP ${response.statusCode})';
  }
}
