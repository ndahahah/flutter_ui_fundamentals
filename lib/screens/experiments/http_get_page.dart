import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../constants.dart';
import '../../models/course.dart';
import '../../widgets/debug_bar.dart';

const String apiUrl = 'https://course-api-pearl.vercel.app/courses';
const String wrongApiUrl = 'https://course-api-pearl.vercel.app/coursez';

Future<List<dynamic>> fetchCourses({String url = apiUrl}) async {
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    return jsonDecode(response.body) as List<dynamic>;
  }

  throw Exception('HTTP ${response.statusCode}');
}

class HttpGetPage extends StatefulWidget {
  const HttpGetPage({super.key});

  @override
  State<HttpGetPage> createState() => _HttpGetPageState();
}

class _HttpGetPageState extends State<HttpGetPage> {
  bool useWrongUrl = false;
  late Future<List<Course>> future;

  String get currentUrl => useWrongUrl ? wrongApiUrl : apiUrl;

  @override
  void initState() {
    super.initState();
    future = load();
  }

  Future<List<Course>> load() async {
    final data = await fetchCourses(url: currentUrl);
    final courses = data
        .map((item) => Course.fromJson(item as Map<String, dynamic>))
        .toList();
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
            Text('URL: $currentUrl', style: const TextStyle(fontSize: 12)),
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
                    return Text(
                      'Gagal: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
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
