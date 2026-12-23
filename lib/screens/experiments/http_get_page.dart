import 'package:flutter/material.dart';

import '../../constants.dart';
import '../../models/course.dart';
import '../../services/course_api_service.dart';
import '../../widgets/debug_bar.dart';
import '../../widgets/error_view.dart';

const String wrongBaseUrl = 'https://course-api-pearl.vercel.app/salah';

class HttpGetPage extends StatefulWidget {
  const HttpGetPage({super.key});

  @override
  State<HttpGetPage> createState() => _HttpGetPageState();
}

class _HttpGetPageState extends State<HttpGetPage> {
  bool useWrongUrl = false;
  late Future<List<Course>> future;

  String get currentBaseUrl => useWrongUrl ? wrongBaseUrl : apiBaseUrl;

  @override
  void initState() {
    super.initState();
    future = load();
  }

  Future<List<Course>> load() async {
    final courses = await CourseApiService(currentBaseUrl).getCourses();
    debugPrint('Jumlah course dari API: ${courses.length}');
    return courses;
  }

  void reload() {
    setState(() {
      future = load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('HTTP GET'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('$studentId - $studentName'),
            const SizedBox(height: 12),
            Text(
              'URL: $currentBaseUrl/courses',
              style: const TextStyle(fontSize: 12),
            ),
            SwitchListTile(
              title: const Text('Gunakan endpoint salah'),
              value: useWrongUrl,
              onChanged: (value) {
                useWrongUrl = value;
                reload();
              },
            ),
            ElevatedButton(onPressed: reload, child: const Text('Muat ulang')),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Course>>(
                future: future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    final message = snapshot.error
                        .toString()
                        .replaceFirst('Exception: ', '');
                    return ErrorView(
                      title: 'Gagal Memuat Data API',
                      message: message,
                      onRetry: reload,
                    );
                  }

                  final courses = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jumlah item: ${courses.length}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'toJson (course pertama): ${courses.first.toJson()}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView(
                          children: courses.map((course) {
                            return ListTile(
                              dense: true,
                              title: Text(course.title),
                              subtitle: Text(
                                '${course.code} • ${course.status}',
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
