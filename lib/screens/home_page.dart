import 'package:flutter/material.dart';

import '../constants.dart';
import '../services/course_service.dart';
import '../utils/responsive.dart';
import '../widgets/breakpoint_layouts.dart';
import '../widgets/course_card.dart';
import '../widgets/summary_card.dart';
import 'detail_page.dart';

class HomePage extends StatefulWidget {
  final Set<String> favorites;
  final void Function(String) onToggleFavorite;

  const HomePage({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<Map<String, dynamic>> studentFuture;

  @override
  void initState() {
    super.initState();
    studentFuture = loadStudentData();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final screenType = size.width < 600 ? 'Compact' : 'Wide';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Learning Home',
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

          if (snapshot.hasError) {
            return Center(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(16),
                color: Colors.purple.shade50,
                child: Text(
                  'Gagal memuat data: ${snapshot.error}',
                  style: const TextStyle(color: Colors.black87, fontSize: 13),
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('Data tidak tersedia'));
          }

          final data = snapshot.data!;
          final student = data['student'] as Map<String, dynamic>;
          final courses = data['courses'] as List<dynamic>;

          final completed = courses
              .where((item) => item['status'] == 'done')
              .length;

          final progress = courses.isEmpty
              ? 0
              : (completed * 100 / courses.length).round();

          final activeCourses = courses.where(
            (item) => item['status'] == 'active',
          );

          final activeCourse = activeCourses.isNotEmpty
              ? activeCourses.first as Map<String, dynamic>
              : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nama: $studentName'),
                      Text('NIM: $studentId'),
                      Text('Width: ${size.width.toStringAsFixed(0)}'),
                      Text('Height: ${size.height.toStringAsFixed(0)}'),
                      Text('Orientation: $orientation'),
                      Text('Layout: $screenType'),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'LayoutBuilder & Breakpoint',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 600) {
                      return const CompactLayout();
                    } else if (constraints.maxWidth < 840) {
                      return const MediumLayout();
                    } else {
                      return const ExpandedLayout();
                    }
                  },
                ),

                const SizedBox(height: 24),

                const Text(
                  'Expanded (Flex 2:1)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: 90,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Expanded\nFlex 2',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: Container(
                        height: 90,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Expanded\nFlex 1',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  'Flexible (FlexFit.loose)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Flexible(
                      fit: FlexFit.loose,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Flexible: ukuran mengikuti kebutuhan isi selama ruang tersedia.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.phone_android,
                      size: 35,
                      color: Colors.green,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  'Wrap (Skill)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Chip akan berpindah ke baris berikutnya jika ruang tidak cukup.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: skills.map((skill) {
                    return Chip(
                      avatar: const Icon(Icons.check_circle, size: 16),
                      label: Text(skill),
                      backgroundColor: Colors.blue.shade50,
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Row Biasa (Geser Horizontal)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Row tidak memindahkan Chip ke baris baru. Geser ke samping untuk melihat semuanya.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),

                const SizedBox(height: 8),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: skills.map((skill) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Chip(label: Text(skill)),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DetailPage(),
                      ),
                    );
                  },
                  child: const Text('Buka Detail'),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Profil dan Form Input',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                const TextField(
                  decoration: InputDecoration(
                    labelText: 'NIM',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Program Studi',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),

                const TextField(
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Alamat',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Ketik Komentar Anda di sini',
                    border: OutlineInputBorder(),
                  ),
                ),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    border: Border.all(color: Colors.blue.shade200),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NIM: ${student['nim']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Nama: ${student['name']}',
                        style: const TextStyle(color: Colors.black87),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: Colors.red.shade50,
                  child: const Text('$studentId - $studentName'),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    const CircleAvatar(
                      radius: 34,
                      backgroundColor: Colors.blue,
                      backgroundImage: AssetImage('assets/images/profile.jpg'),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeCourse?['title'] ?? 'Learning Home',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            activeCourse == null
                                ? 'Semua materi'
                                : 'Kode: ${activeCourse['code']}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                            ),
                          ),
                          if (activeCourse != null)
                            const Text(
                              'Sedang dipelajari',
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: buildSummaryCard('Topik', '${courses.length}'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: buildSummaryCard('Progress', '$progress%')),
                    const SizedBox(width: 12),
                    Expanded(
                      child: buildSummaryCard(
                        'Favorite',
                        '${widget.favorites.length}',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                const Text(
                  'Daftar Materi',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 10),

                LayoutBuilder(
                  builder: (context, constraints) {
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columnsFor(constraints.maxWidth),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.5,
                      ),
                      itemCount: courses.length,
                      itemBuilder: (context, index) {
                        final course = courses[index] as Map<String, dynamic>;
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
                          isFavorite: widget.favorites.contains(course['code']),
                          onFavoriteChanged: () =>
                              widget.onToggleFavorite(course['code'] as String),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 8),

                Center(
                  child: Text(
                    'Data list dimuat dari JSON statik',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
