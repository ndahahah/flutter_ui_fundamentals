import 'package:flutter/material.dart';

import '../constants.dart';
import '../services/course_service.dart';
import '../utils/responsive.dart';
import '../widgets/course_card.dart';
import '../widgets/state_info_card.dart';

class CoursesPage extends StatefulWidget {
  final Set<String> favorites;
  final void Function(String) onToggleFavorite;

  const CoursesPage({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
  });

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  late Future<Map<String, dynamic>> studentFuture;
  String query = '';

  @override
  void initState() {
    super.initState();
    studentFuture = loadStudentData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Course Explorer',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: studentFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }

          final allCourses = snapshot.data!['courses'] as List<dynamic>;
          final courses = allCourses.where((c) {
            final title = (c['title'] as String).toLowerCase();
            final code = (c['code'] as String).toLowerCase();
            final q = query.toLowerCase();
            return title.contains(q) || code.contains(q);
          }).toList();

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('$studentId - $studentName'),
              ),
              const StateInfoCard(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Favorite: ${widget.favorites.length}'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => query = value),
                  decoration: const InputDecoration(
                    hintText: 'Search courses...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              Expanded(
                child: courses.isEmpty
                    ? const Center(child: Text('Course tidak ditemukan'))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columnsFor(
                                    constraints.maxWidth,
                                  ),
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 2.5,
                                ),
                            itemCount: courses.length,
                            itemBuilder: (context, index) {
                              final course =
                                  courses[index] as Map<String, dynamic>;
                              final status = course['status'] as String;

                              final statusText = status == 'done'
                                  ? 'Selesai'
                                  : status == 'active'
                                  ? 'Berjalan'
                                  : 'Belum';

                              final statusColor = status == 'done'
                                  ? Colors.green.shade700
                                  : status == 'active'
                                  ? Colors.deepOrange
                                  : Colors.grey.shade600;

                              return CourseCard(
                                course: course,
                                statusText: statusText,
                                statusColor: statusColor,
                                isFavorite: widget.favorites.contains(
                                  course['code'],
                                ),
                                onFavoriteChanged: () => widget
                                    .onToggleFavorite(course['code'] as String),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
