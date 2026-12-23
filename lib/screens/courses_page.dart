import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/course_provider.dart';
import '../utils/responsive.dart';
import '../widgets/course_card.dart';
import '../widgets/error_view.dart';
import '../widgets/state_info_card.dart';
import 'course_form_page.dart';

class CoursesPage extends StatefulWidget {
  const CoursesPage({super.key});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();

    Widget content;
    if (provider.isLoading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (provider.error != null) {
      content = ErrorView(
        message: provider.error!,
        onRetry: provider.loadCourses,
      );
    } else if (provider.courses.isEmpty) {
      content = const Center(child: Text('Data course belum tersedia'));
    } else {
      final q = query.toLowerCase();
      final courses = provider.courses.where((c) {
        return c.title.toLowerCase().contains(q) ||
            c.code.toLowerCase().contains(q);
      }).toList();

      content = courses.isEmpty
          ? const Center(child: Text('Course tidak ditemukan'))
          : LayoutBuilder(
              builder: (context, constraints) {
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columnsFor(constraints.maxWidth),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    return CourseCard(course: courses[index]);
                  },
                );
              },
            );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah course',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CourseFormPage()),
          );
        },
        child: const Icon(Icons.add),
      ),
      appBar: AppBar(
        title: const Text(
          'Course Data Manager',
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
              child: Text(
                'Courses: ${provider.courses.length} • '
                'Favorite: ${provider.favoriteCount}',
              ),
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
          Expanded(child: content),
        ],
      ),
    );
  }
}
