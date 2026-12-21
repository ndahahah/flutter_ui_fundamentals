import '../models/course.dart';
import '../constants.dart';
import '../services/course_api_service.dart';
import 'course_repository.dart';

class DemoCourseRepository extends CourseRepository {
  final bool shouldFail;

  DemoCourseRepository({required this.shouldFail}) : super(CourseApiService(apiBaseUrl));

  @override
  Future<List<Course>> getCourses() async {
    await Future.delayed(const Duration(seconds: 2));
    if (shouldFail) {
      throw Exception('Gagal memuat data course');
    }
    return super.getCourses();
  }
}
