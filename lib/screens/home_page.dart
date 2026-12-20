import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants.dart';
import '../providers/course_provider.dart';
import '../utils/responsive.dart';
import '../widgets/breakpoint_layouts.dart';
import '../widgets/course_card.dart';
import '../widgets/summary_card.dart';
import 'detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final orientation = MediaQuery.of(context).orientation;
    final screenType = size.width < 600 ? 'Compact' : 'Wide';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Learning Dashboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Builder(
        builder: (context) {
          final provider = context.watch<CourseProvider>();

          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(16),
                color: Colors.purple.shade50,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gagal memuat data: ${provider.error}',
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => provider.loadCourses(),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final courses = provider.courses;

          final completed = courses.where((c) => c.status == 'done').length;

          final progress = courses.isEmpty
              ? 0
              : (completed * 100 / courses.length).round();

          final activeCourses = courses.where((c) => c.status == 'active');

          final activeCourse = activeCourses.isNotEmpty
              ? activeCourses.first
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
                        'NIM: $studentId',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Nama: $studentName',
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
                            activeCourse?.title ?? 'Learning Dashboard',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            activeCourse == null
                                ? 'Semua materi'
                                : 'Kode: ${activeCourse.code}',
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
                      child: Consumer<CourseProvider>(
                        builder: (context, provider, child) {
                          return buildSummaryCard(
                            'Favorite',
                            '${provider.favoriteCount}',
                          );
                        },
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
                        return CourseCard(course: courses[index]);
                      },
                    );
                  },
                ),

                const SizedBox(height: 8),

                Center(
                  child: Text(
                    'Data dimuat melalui Provider, Repository, dan Service',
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
