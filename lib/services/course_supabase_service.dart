import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/course.dart';
import 'course_data_source.dart';

class CourseSupabaseService implements CourseDataSource {
  final supabase = Supabase.instance.client;

  @override
  Future<List<Course>> getCourses() async {
    try {
      final data = await supabase.from('courses').select().order('id');

      return (data as List)
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception(_errorMessage(e, 'Gagal mengambil course'));
    }
  }

  @override
  Future<Course> createCourse(Course course) async {
    try {
      final row = await supabase
          .from('courses')
          .insert(course.toJson())
          .select()
          .single();

      return Course.fromJson(row);
    } on PostgrestException catch (e) {
      throw Exception(_errorMessage(e, 'Gagal membuat course'));
    }
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    try {
      final rows = await supabase
          .from('courses')
          .update(course.toJson())
          .eq('id', id)
          .select();

      if (rows.isEmpty) {
        throw Exception('Course tidak ditemukan atau tidak boleh diubah');
      }
    } on PostgrestException catch (e) {
      throw Exception(_errorMessage(e, 'Gagal memperbarui course'));
    }
  }

  @override
  Future<void> deleteCourse(int id) async {
    try {
      final rows = await supabase
          .from('courses')
          .delete()
          .eq('id', id)
          .select();

      if (rows.isEmpty) {
        throw Exception('Course tidak ditemukan atau tidak boleh dihapus');
      }
    } on PostgrestException catch (e) {
      throw Exception(_errorMessage(e, 'Gagal menghapus course'));
    }
  }

  String _errorMessage(PostgrestException e, String fallback) {
    if (e.code == '23505') return 'Kode course sudah dipakai';
    if (e.code == '23514') return 'Data tidak memenuhi aturan tabel';
    return e.message.isEmpty ? fallback : e.message;
  }
}
