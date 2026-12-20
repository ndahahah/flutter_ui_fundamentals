import 'package:flutter/material.dart';

import '../constants.dart';
import '../screens/course_detail_page.dart';

class CourseCard extends StatelessWidget {
  final Map<String, dynamic> course;
  final String statusText;
  final Color statusColor;
  final bool isFavorite;
  final VoidCallback onFavoriteChanged;

  const CourseCard({
    super.key,
    required this.course,
    required this.statusText,
    required this.statusColor,
    required this.isFavorite,
    required this.onFavoriteChanged,
  });

  void showCourseInfo(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              course['title'] as String,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Kode: ${course['code']}'),
            Text('SKS: ${course['credits']}'),
            Text('Status: $statusText'),
            const Divider(height: 24),
            const Text('Nama: $studentName'),
            const Text('NIM: $studentId'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = course['category'] ?? 'Umum';

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.blueGrey.shade100),
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => CourseDetailPage(course: course)),
          );

          if (result == true && context.mounted) {
            if (!isFavorite) onFavoriteChanged();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '${course['title']} ditambahkan ke favorite '
                  '($studentId - $studentName)',
                ),
              ),
            );
          }
        },
        onLongPress: () => showCourseInfo(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course['title'] as String,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$statusText • ${course['code']} • '
                      '${course['credits']} SKS • $category',
                      style: TextStyle(color: statusColor, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Favorite',
                onPressed: onFavoriteChanged,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
