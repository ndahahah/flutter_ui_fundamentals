import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants.dart';
import '../../providers/course_provider.dart';
import '../../widgets/debug_bar.dart';

class CourseModelPage extends StatefulWidget {
  const CourseModelPage({super.key});

  @override
  State<CourseModelPage> createState() => _CourseModelPageState();
}

class _CourseModelPageState extends State<CourseModelPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) context.read<CourseProvider>().loadCourses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final courses = provider.courses;

    Widget body;
    if (provider.error != null) {
      body = Center(child: Text('Gagal memuat data: ${provider.error}'));
    } else if (provider.isLoading || courses.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final course = courses.first;
      body = Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('$studentId - $studentName'),
            const SizedBox(height: 20),
            const Text(
              'Hasil Course.fromJson()',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('Tipe: ${course.runtimeType}'),
            Text('Kode: ${course.code}'),
            Text('Judul: ${course.title}'),
            Text('SKS: ${course.credits}'),
            Text('Status: ${course.status}'),
            Text('Kategori: ${course.category}'),
            const SizedBox(height: 20),
            const Text(
              'Alur: Provider -> CourseRepository -> CourseApiService',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Total course dimuat: ${courses.length}'),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: courses.map((c) {
                  return ListTile(
                    dense: true,
                    title: Text(c.title),
                    subtitle: Text('${c.code} • ${c.credits} SKS'),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(appBar: debugBar('Repository'), body: body);
  }
}
