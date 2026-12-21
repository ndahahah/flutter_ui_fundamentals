import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import 'course_form_page.dart';

class CourseDetailPage extends StatelessWidget {
  final Course initialCourse;

  const CourseDetailPage({super.key, required Course course})
    : initialCourse = course;

  Future<void> confirmDelete(BuildContext context, Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus course?'),
        content: Text('Course "${course.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    final provider = context.read<CourseProvider>();
    final success = await provider.deleteCourse(course);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Course "${course.title}" berhasil dihapus'
              : 'Gagal menghapus: ${provider.saveError}',
        ),
      ),
    );

    if (success) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final course = provider.courses.firstWhere(
      (c) => c.code == initialCourse.code,
      orElse: () => initialCourse,
    );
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
            Wrap(
              spacing: 12,
              runSpacing: 8,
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
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseFormPage(course: course),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
                OutlinedButton.icon(
                  onPressed: provider.isSaving
                      ? null
                      : () => confirmDelete(context, course),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                ),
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
