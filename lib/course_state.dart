import 'package:flutter/foundation.dart';

class CourseProvider extends ChangeNotifier {
  final Set<String> favorites = {};

  bool isFavorite(String id) => favorites.contains(id);

  int get favoriteCount => favorites.length;

  void toggleFavorite(String id) {
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    notifyListeners();
  }
}
