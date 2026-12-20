import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';

class CourseDetailPage extends StatelessWidget {
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final code = course.code;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Course'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              course.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Kode: ${course.code}'),
            Text('SKS: ${course.credits}'),
            Text('Status: ${course.statusLabel}'),
            Consumer<CourseProvider>(
              builder: (context, provider, child) {
                final isFavorite = provider.isFavorite(code);
                return Text('Favorite: ${isFavorite ? 'Ya' : 'Tidak'}');
              },
            ),
            const Divider(height: 32),
            Text('Nama: $studentName'),
            Text('NIM: $studentId'),
            const SizedBox(height: 24),
            Row(
              children: [
                Consumer<CourseProvider>(
                  builder: (context, provider, child) {
                    final isFavorite = provider.isFavorite(code);
                    return ElevatedButton.icon(
                      onPressed: () {
                        context.read<CourseProvider>().toggleFavorite(code);
                        if (!isFavorite) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${course.title} ditambahkan ke favorite '
                                '($studentId - $studentName)',
                              ),
                            ),
                          );
                        }
                      },
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text(
                        isFavorite ? 'Hapus dari Favorite' : 'Tambah ke Favorite',
                      ),
                    );
                  },
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
