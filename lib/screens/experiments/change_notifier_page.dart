import 'package:flutter/material.dart';

import '../../constants.dart';
import '../../providers/course_provider.dart';
import '../../repositories/course_repository.dart';
import '../../services/course_api_service.dart';
import '../../widgets/debug_bar.dart';

class ChangeNotifierPage extends StatefulWidget {
  const ChangeNotifierPage({super.key});

  @override
  State<ChangeNotifierPage> createState() => _ChangeNotifierPageState();
}

class _ChangeNotifierPageState extends State<ChangeNotifierPage> {
  final CourseProvider courseState = CourseProvider(
    CourseRepository(CourseApiService(apiBaseUrl)),
  );

  final List<String> titles = const [
    'Git & GitHub',
    'Dart Fundamentals',
    'Flutter UI Fundamentals',
    'Navigation',
    'State Management',
  ];

  @override
  void dispose() {
    courseState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('ChangeNotifier'),
      body: ListenableBuilder(
        listenable: courseState,
        builder: (context, child) {
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('$studentId - $studentName'),
              ),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('Favorite: ${courseState.favoriteCount}'),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: titles.map((title) {
                    final isFav = courseState.isFavorite(title);
                    return ListTile(
                      title: Text(title),
                      trailing: IconButton(
                        onPressed: () => courseState.toggleFavorite(title),
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : Colors.grey,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
