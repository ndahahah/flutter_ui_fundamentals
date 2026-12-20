import 'package:flutter/material.dart';

import '../../constants.dart';
import '../../widgets/debug_bar.dart';

class FavoriteExperimentPage extends StatefulWidget {
  const FavoriteExperimentPage({super.key});

  @override
  State<FavoriteExperimentPage> createState() =>
      _FavoriteExperimentPageState();
}

class _FavoriteExperimentPageState extends State<FavoriteExperimentPage> {
  final List<String> favorites = [];

  final List<String> titles = const [
    'Git & GitHub',
    'Dart Fundamentals',
    'Flutter UI Fundamentals',
    'Navigation',
    'State Management',
  ];

  void toggleFavorite(String title) {
    setState(() {
      if (favorites.contains(title)) {
        favorites.remove(title);
      } else {
        favorites.add(title);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('Eksperimen Favorites'),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('$studentId - $studentName'),
          ),
          FavoriteSummary(favorites: favorites),
          Expanded(
            child: CourseListChild(
              titles: titles,
              favorites: favorites,
              onToggle: toggleFavorite,
            ),
          ),
        ],
      ),
    );
  }
}

class FavoriteSummary extends StatelessWidget {
  final List<String> favorites;

  const FavoriteSummary({super.key, required this.favorites});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        favorites.isEmpty
            ? 'Belum ada favorite'
            : 'Favorite (${favorites.length}): ${favorites.join(', ')}',
      ),
    );
  }
}

class CourseListChild extends StatelessWidget {
  final List<String> titles;
  final List<String> favorites;
  final void Function(String) onToggle;

  const CourseListChild({
    super.key,
    required this.titles,
    required this.favorites,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: titles.length,
      itemBuilder: (context, index) {
        final title = titles[index];
        return CourseTile(
          title: title,
          isFavorite: favorites.contains(title),
          onToggle: onToggle,
        );
      },
    );
  }
}

class CourseTile extends StatelessWidget {
  final String title;
  final bool isFavorite;
  final void Function(String) onToggle;

  const CourseTile({
    super.key,
    required this.title,
    required this.isFavorite,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: IconButton(
        onPressed: () => onToggle(title),
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.red : Colors.grey,
        ),
      ),
    );
  }
}
