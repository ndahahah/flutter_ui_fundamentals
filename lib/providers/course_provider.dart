import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  final Set<String> favorites = {};
  List<Course> courses = [];
  bool isLoading = false;
  String? error;
  bool isSaving = false;
  String? saveError;
  bool _disposed = false;

  bool isFavorite(String id) => favorites.contains(id);

  int get favoriteCount => favorites.length;

  Future<void> loadCourses() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      courses = await repository.getCourses();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _runSave(Future<void> Function() action) async {
    if (isSaving) return false;

    isSaving = true;
    saveError = null;
    notifyListeners();

    try {
      await action();
      await loadCourses();
      return true;
    } catch (e) {
      saveError = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> createCourse(Course course) {
    return _runSave(() => repository.createCourse(course));
  }

  Future<bool> updateCourse(int id, Course course) {
    return _runSave(() => repository.updateCourse(id, course));
  }

  Future<bool> deleteCourse(Course course) {
    final id = course.id;
    if (id == null) {
      saveError = 'Course ini tidak memiliki id';
      return Future.value(false);
    }

    return _runSave(() async {
      await repository.deleteCourse(id);
      favorites.remove(course.code);
    });
  }

  void toggleFavorite(String id) {
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
