import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/course.dart';
import '../utils/error_handler.dart';
import 'course_data_source.dart';

class CourseSupabaseService implements CourseDataSource {
  final supabase = Supabase.instance.client;

  static const Duration _requestTimeout = Duration(seconds: 10);

  @override
  Future<List<Course>> getCourses() async {
    try {
      final data = await supabase
          .from('courses')
          .select()
          .order('id')
          .timeout(_requestTimeout);

      return (data as List)
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      logSafeError('CourseSupabaseService.getCourses', e);
      throw Exception(mapPostgrestError(e, fallback: 'Gagal mengambil course'));
    } catch (e) {
      logSafeError('CourseSupabaseService.getCourses', e);
      throw Exception(
        mapNetworkError(e, fallback: 'Gagal mengambil course'),
      );
    }
  }

  @override
  Future<Course> createCourse(Course course) async {
    try {
      final row = await supabase
          .from('courses')
          .insert(course.toJson())
          .select()
          .single()
          .timeout(_requestTimeout);

      return Course.fromJson(row);
    } on PostgrestException catch (e) {
      logSafeError('CourseSupabaseService.createCourse', e);
      throw Exception(mapPostgrestError(e, fallback: 'Gagal membuat course'));
    } catch (e) {
      logSafeError('CourseSupabaseService.createCourse', e);
      throw Exception(mapNetworkError(e, fallback: 'Gagal membuat course'));
    }
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    try {
      final rows = await supabase
          .from('courses')
          .update(course.toJson())
          .eq('id', id)
          .select()
          .timeout(_requestTimeout);

      if (rows.isEmpty) {
        throw Exception('Course tidak ditemukan atau tidak boleh diubah');
      }
    } on PostgrestException catch (e) {
      logSafeError('CourseSupabaseService.updateCourse', e);
      throw Exception(
        mapPostgrestError(e, fallback: 'Gagal memperbarui course'),
      );
    } catch (e) {
      logSafeError('CourseSupabaseService.updateCourse', e);
      throw Exception(
        mapNetworkError(e, fallback: 'Gagal memperbarui course'),
      );
    }
  }

  @override
  Future<void> deleteCourse(int id) async {
    try {
      final rows = await supabase
          .from('courses')
          .delete()
          .eq('id', id)
          .select()
          .timeout(_requestTimeout);

      if (rows.isEmpty) {
        throw Exception('Course tidak ditemukan atau tidak boleh dihapus');
      }
    } on PostgrestException catch (e) {
      logSafeError('CourseSupabaseService.deleteCourse', e);
      throw Exception(mapPostgrestError(e, fallback: 'Gagal menghapus course'));
    } catch (e) {
      logSafeError('CourseSupabaseService.deleteCourse', e);
      throw Exception(mapNetworkError(e, fallback: 'Gagal menghapus course'));
    }
  }
}
