import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../constants.dart';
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
  late Future<List<dynamic>> future;

  String get currentUrl => useWrongUrl ? wrongApiUrl : apiUrl;

  @override
  void initState() {
    super.initState();
    future = load();
  }

  Future<List<dynamic>> load() async {
    final data = await fetchCourses(url: currentUrl);
    debugPrint('Jumlah course dari API: ${data.length}');
    return data;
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
              child: FutureBuilder<List<dynamic>>(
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

                  final data = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jumlah item: ${data.length}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView(
                          children: data.map((item) {
                            return ListTile(
                              dense: true,
                              title: Text('${item['title']}'),
                              subtitle: Text(
                                '${item['code']} • ${item['credits']} SKS • '
                                '${item['status']}',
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
