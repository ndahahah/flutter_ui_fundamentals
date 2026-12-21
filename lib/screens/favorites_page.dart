import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/course_provider.dart';
import '../widgets/error_view.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final favoriteCourses = provider.courses
        .where((course) => provider.isFavorite(course.code))
        .toList();

    Widget body;
    if (provider.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      body = ErrorView(
        message: provider.error!,
        onRetry: provider.loadCourses,
      );
    } else if (favoriteCourses.isEmpty) {
      body = const Center(child: Text('Belum ada course favorite'));
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: favoriteCourses.map((course) {
          return Card(
            child: ListTile(
              title: Text(course.title),
              subtitle: Text('${course.code} • ${course.credits} SKS'),
              trailing: IconButton(
                tooltip: 'Hapus dari favorite',
                onPressed: () {
                  context.read<CourseProvider>().toggleFavorite(course.code);
                },
                icon: const Icon(Icons.favorite, color: Colors.red),
              ),
            ),
          );
        }).toList(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorites',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$studentId - $studentName\nTotal favorite: ${provider.favoriteCount}',
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
