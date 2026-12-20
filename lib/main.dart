import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'course_state.dart';
import 'models/course.dart';
import 'repositories/course_repository.dart';
import 'services/course_service.dart';

const String studentName = 'Putu Indah Susanti';
const String studentId = '2415051079';

const List<String> skills = [
  'Flutter',
  'Dart',
  'UI Design',
  'Firebase',
  'Git',
  'Programming',
];

int columnsFor(double width) {
  if (width < 600) return 1;
  if (width < 840) return 2;
  return 3;
}

Future<Map<String, dynamic>> loadStudentData() => CourseService().loadData();

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(CourseRepository(CourseService())),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const MainShell(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  final Set<String> favorites;
  final void Function(String) onToggleFavorite;

  const DashboardPage({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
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
          'Learning Dashboard',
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
                            activeCourse?['title'] ?? 'Learning Dashboard',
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

class CompactLayout extends StatelessWidget {
  const CompactLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.blue),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.smartphone, size: 35, color: Colors.blue),
          const SizedBox(height: 10),
          const Text(
            'Compact Layout',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          Text('Nama: $studentName'),
          Text('NIM: $studentId'),
          const Text('Kategori: Compact'),
        ],
      ),
    );
  }
}

class MediumLayout extends StatelessWidget {
  const MediumLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        border: Border.all(color: Colors.green),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.tablet_android, size: 45, color: Colors.green),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Medium Layout',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                Text('Nama: $studentName'),
                Text('NIM: $studentId'),
                const Text('Kategori: Medium'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExpandedLayout extends StatelessWidget {
  const ExpandedLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.purple.shade50,
        border: Border.all(color: Colors.purple),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.desktop_windows, size: 50, color: Colors.purple),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Expanded Layout',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                Text('Nama: $studentName'),
                Text('NIM: $studentId'),
                const Text('Kategori: Expanded'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget buildSummaryCard(String label, String value) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.blue.shade50,
      border: Border.all(color: Colors.blue.shade100),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            color: Colors.blue.shade800,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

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

class DetailPage extends StatelessWidget {
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Halaman Detail'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Nama: $studentName'),
            Text('NIM: $studentId'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}

class CourseDetailPage extends StatelessWidget {
  final Map<String, dynamic> course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final status = course['status'] as String;
    final statusText = status == 'done'
        ? 'Selesai'
        : status == 'active'
        ? 'Berjalan'
        : 'Belum';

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
              course['title'] as String,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Kode: ${course['code']}'),
            Text('SKS: ${course['credits']}'),
            Text('Status: $statusText'),
            const Divider(height: 32),
            Text('Nama: $studentName'),
            Text('NIM: $studentId'),
            const SizedBox(height: 24),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.favorite),
                  label: const Text('Favorite'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  // satu sumber data favorites untuk seluruh aplikasi
  final Set<String> favorites = {};

  void toggleFavorite(String code) {
    setState(() {
      if (!favorites.remove(code)) {
        favorites.add(code);
      }
    });
  }

  List<Widget> get pages => [
    DashboardPage(favorites: favorites, onToggleFavorite: toggleFavorite),
    CoursesPage(favorites: favorites, onToggleFavorite: toggleFavorite),
    const ProfilePage(),
  ];

  Widget buildNavigationBar() {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        setState(() => selectedIndex = index);
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.school), label: 'Courses'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }

  Widget buildNavigationRail() {
    return NavigationRail(
      selectedIndex: selectedIndex,
      labelType: NavigationRailLabelType.all,
      onDestinationSelected: (index) {
        setState(() => selectedIndex = index);
      },
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.home), label: Text('Home')),
        NavigationRailDestination(
          icon: Icon(Icons.school),
          label: Text('Courses'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person),
          label: Text('Profile'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final content = IndexedStack(index: selectedIndex, children: pages);

        if (constraints.maxWidth < 840) {
          return Scaffold(
            body: content,
            bottomNavigationBar: buildNavigationBar(),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              buildNavigationRail(),
              const VerticalDivider(width: 1),
              Expanded(child: content),
            ],
          ),
        );
      },
    );
  }
}

class CoursesPage extends StatefulWidget {
  final Set<String> favorites;
  final void Function(String) onToggleFavorite;

  const CoursesPage({
    super.key,
    required this.favorites,
    required this.onToggleFavorite,
  });

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  late Future<Map<String, dynamic>> studentFuture;
  String query = '';

  @override
  void initState() {
    super.initState();
    studentFuture = loadStudentData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Course Explorer',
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

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }

          final allCourses = snapshot.data!['courses'] as List<dynamic>;
          final courses = allCourses.where((c) {
            final title = (c['title'] as String).toLowerCase();
            final code = (c['code'] as String).toLowerCase();
            final q = query.toLowerCase();
            return title.contains(q) || code.contains(q);
          }).toList();

          return Column(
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
                  child: Text('Favorite: ${widget.favorites.length}'),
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
              Expanded(
                child: courses.isEmpty
                    ? const Center(child: Text('Course tidak ditemukan'))
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columnsFor(
                                    constraints.maxWidth,
                                  ),
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 2.5,
                                ),
                            itemCount: courses.length,
                            itemBuilder: (context, index) {
                              final course =
                                  courses[index] as Map<String, dynamic>;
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
                                isFavorite: widget.favorites.contains(
                                  course['code'],
                                ),
                                onFavoriteChanged: () => widget
                                    .onToggleFavorite(course['code'] as String),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue,
                backgroundImage: AssetImage('assets/images/profile.jpg'),
              ),
              const SizedBox(height: 16),
              const Text(
                studentName,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text('NIM: $studentId'),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FeedbackFormPage()),
                  );
                },
                icon: const Icon(Icons.rate_review),
                label: const Text('Isi Feedback'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DebugChallengePage(),
                    ),
                  );
                },
                child: const Text('Debugging Challenge'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const FavoriteExperimentPage(),
                    ),
                  );
                },
                child: const Text('Eksperimen Favorites'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ValueNotifierPage(),
                    ),
                  );
                },
                child: const Text('Eksperimen ValueNotifier'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChangeNotifierPage(),
                    ),
                  );
                },
                child: const Text('Eksperimen ChangeNotifier'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProviderDemoPage()),
                  );
                },
                child: const Text('Eksperimen Provider'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CourseModelPage()),
                  );
                },
                child: const Text('Eksperimen Model Course'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AsyncStatePage()),
                  );
                },
                child: const Text('Eksperimen Async State'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FeedbackFormPage extends StatefulWidget {
  const FeedbackFormPage({super.key});

  @override
  State<FeedbackFormPage> createState() => _FeedbackFormPageState();
}

class _FeedbackFormPageState extends State<FeedbackFormPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController(text: studentName);
  final nimController = TextEditingController(text: studentId);
  final commentController = TextEditingController();

  String? resultText;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    nimController.dispose();
    commentController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) {
      setState(() => resultText = null);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Kirim feedback sekarang?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      isLoading = true;
      resultText = null;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      isLoading = false;
      resultText =
          'Nama: ${nameController.text.trim()}\n'
          'NIM: ${nimController.text.trim()}\n'
          'Komentar: ${commentController.text.trim()}';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Feedback berhasil dikirim ($studentId - $studentName)'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Feedback'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Form(
              key: formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nimController,
                    decoration: const InputDecoration(
                      labelText: 'NIM',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'NIM wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: commentController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Komentar',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length < 5) {
                        return 'Komentar minimal 5 karakter';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isLoading ? null : submit,
              child: const Text('Kirim'),
            ),
            if (isLoading) ...[
              const SizedBox(height: 20),
              const Center(child: CircularProgressIndicator()),
            ],
            if (resultText != null) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  border: Border.all(color: Colors.green),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Feedback diterima',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(resultText!),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

const String longText =
    '$studentId - $studentName - teks sangat panjang sekali agar melebihi lebar layar perangkat ini';

AppBar debugBar(String title) => AppBar(
  title: Text(title),
  backgroundColor: Colors.blue,
  foregroundColor: Colors.white,
);

class DebugChallengePage extends StatelessWidget {
  const DebugChallengePage({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    return Scaffold(
      appBar: debugBar('Debugging Challenge'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('$studentId - $studentName'),
          const SizedBox(height: 12),
          ListTile(
            title: const Text('Row overflow'),
            onTap: () => open(const CaseAPage()),
          ),
          ListTile(
            title: const Text('ListView unbounded'),
            onTap: () => open(const CaseBPage()),
          ),
          ListTile(
            title: const Text('Keyboard overflow'),
            onTap: () => open(const CaseCPage()),
          ),
          ListTile(
            title: const Text('Navigasi ganda'),
            onTap: () => open(const CaseDPage()),
          ),
        ],
      ),
    );
  }
}

class CaseAPage extends StatefulWidget {
  const CaseAPage({super.key});
  @override
  State<CaseAPage> createState() => _CaseAPageState();
}

class _CaseAPageState extends State<CaseAPage> {
  bool fixed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('Row Overflow'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Versi diperbaiki (Expanded)'),
              value: fixed,
              onChanged: (v) => setState(() => fixed = v),
            ),
            Row(
              children: [
                const Icon(Icons.info),
                const SizedBox(width: 8),
                fixed
                    ? const Expanded(child: Text(longText))
                    : const Text(longText),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CaseBPage extends StatefulWidget {
  const CaseBPage({super.key});
  @override
  State<CaseBPage> createState() => _CaseBPageState();
}

class _CaseBPageState extends State<CaseBPage> {
  bool fixed = false;

  @override
  Widget build(BuildContext context) {
    final list = ListView.builder(
      itemCount: 20,
      itemBuilder: (_, i) => ListTile(title: Text('Item ${i + 1}')),
    );

    return Scaffold(
      appBar: debugBar('ListView Unbounded'),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Versi diperbaiki (Expanded)'),
            value: fixed,
            onChanged: (v) => setState(() => fixed = v),
          ),
          const Text('$studentId - $studentName'),
          fixed ? Expanded(child: list) : list,
        ],
      ),
    );
  }
}

class CaseCPage extends StatefulWidget {
  const CaseCPage({super.key});
  @override
  State<CaseCPage> createState() => _CaseCPageState();
}

class _CaseCPageState extends State<CaseCPage> {
  bool fixed = false;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        SwitchListTile(
          title: const Text('Versi diperbaiki (SingleChildScrollView)'),
          value: fixed,
          onChanged: (v) => setState(() => fixed = v),
        ),
        const SizedBox(
          height: 350,
          child: Center(child: Text('$studentId - $studentName')),
        ),
        const TextField(
          decoration: InputDecoration(
            labelText: 'Komentar',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: () {}, child: const Text('Kirim')),
      ],
    );

    return Scaffold(
      appBar: debugBar('Keyboard Overflow'),
      body: fixed
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: content,
            )
          : Padding(padding: const EdgeInsets.all(16), child: content),
    );
  }
}

class CaseDPage extends StatefulWidget {
  const CaseDPage({super.key});
  @override
  State<CaseDPage> createState() => _CaseDPageState();
}

class _CaseDPageState extends State<CaseDPage> {
  bool fixed = false;
  bool isNavigating = false;
  int pushCount = 0;

  Future<void> openNext() async {
    if (fixed && isNavigating) return;
    isNavigating = true;
    setState(() => pushCount++);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: debugBar('Halaman Tujuan'),
          body: const Center(child: Text('$studentId - $studentName')),
        ),
      ),
    );
    isNavigating = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('Navigasi Ganda'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Versi diperbaiki (guard isNavigating)'),
              value: fixed,
              onChanged: (v) => setState(() {
                fixed = v;
                pushCount = 0;
              }),
            ),
            const Text('$studentId - $studentName'),
            const SizedBox(height: 12),
            Text('Jumlah push: $pushCount'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: openNext,
              child: const Text('Buka Halaman'),
            ),
          ],
        ),
      ),
    );
  }
}

class StateInfoCard extends StatefulWidget {
  const StateInfoCard({super.key});

  @override
  State<StateInfoCard> createState() => _StateInfoCardState();
}

class _StateInfoCardState extends State<StateInfoCard> {
  bool showDetail = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Klasifikasi State',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => showDetail = !showDetail),
                child: Text(showDetail ? 'Sembunyikan' : 'Tampilkan'),
              ),
            ],
          ),
          if (showDetail) ...[
            const Text('Local: query pencarian, showDetail, isLoading form'),
            const Text('Shared: daftar course, favorites'),
            const SizedBox(height: 6),
            const Text('$studentId - $studentName'),
          ],
        ],
      ),
    );
  }
}

class FavoriteExperimentPage extends StatefulWidget {
  const FavoriteExperimentPage({super.key});

  @override
  State<FavoriteExperimentPage> createState() => _FavoriteExperimentPageState();
}

class _FavoriteExperimentPageState extends State<FavoriteExperimentPage> {
  final List<String> favorites = [];

  final List<String> titles = const [
    'Git & GitHub',
    'Dart Fundamentals',
    'Flutter UI Fundamentals',
    'Navigation',
    'State Management',
  ];

  void toggleFavorite(String title) {
    setState(() {
      if (favorites.contains(title)) {
        favorites.remove(title);
      } else {
        favorites.add(title);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('Eksperimen Favorites'),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('$studentId - $studentName'),
          ),
          FavoriteSummary(favorites: favorites),
          Expanded(
            child: CourseListChild(
              titles: titles,
              favorites: favorites,
              onToggle: toggleFavorite,
            ),
          ),
        ],
      ),
    );
  }
}

class FavoriteSummary extends StatelessWidget {
  final List<String> favorites;

  const FavoriteSummary({super.key, required this.favorites});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        favorites.isEmpty
            ? 'Belum ada favorite'
            : 'Favorite (${favorites.length}): ${favorites.join(', ')}',
      ),
    );
  }
}

class CourseListChild extends StatelessWidget {
  final List<String> titles;
  final List<String> favorites;
  final void Function(String) onToggle;

  const CourseListChild({
    super.key,
    required this.titles,
    required this.favorites,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: titles.length,
      itemBuilder: (context, index) {
        final title = titles[index];
        return CourseTile(
          title: title,
          isFavorite: favorites.contains(title),
          onToggle: onToggle,
        );
      },
    );
  }
}

class CourseTile extends StatelessWidget {
  final String title;
  final bool isFavorite;
  final void Function(String) onToggle;

  const CourseTile({
    super.key,
    required this.title,
    required this.isFavorite,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: IconButton(
        onPressed: () => onToggle(title),
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.red : Colors.grey,
        ),
      ),
    );
  }
}

class ValueNotifierPage extends StatefulWidget {
  const ValueNotifierPage({super.key});

  @override
  State<ValueNotifierPage> createState() => _ValueNotifierPageState();
}

class _ValueNotifierPageState extends State<ValueNotifierPage> {
  final ValueNotifier<int> favoriteCount = ValueNotifier(0);
  int setStateCount = 0;
  int buildCount = 0;

  @override
  void dispose() {
    favoriteCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    buildCount++;

    return Scaffold(
      appBar: debugBar('ValueNotifier'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('$studentId - $studentName'),
            const SizedBox(height: 20),
            const Text(
              'ValueNotifier + ValueListenableBuilder',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder<int>(
              valueListenable: favoriteCount,
              builder: (context, value, child) {
                return Text(
                  'Jumlah favorite: $value',
                  style: const TextStyle(fontSize: 18),
                );
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () {
                    if (favoriteCount.value > 0) favoriteCount.value--;
                  },
                  child: const Text('-'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => favoriteCount.value++,
                  child: const Text('+'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'setState()',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Jumlah favorite: $setStateCount',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => setState(() => setStateCount++),
              child: const Text('+ (setState)'),
            ),
            const SizedBox(height: 24),
            Text('Jumlah build halaman: $buildCount'),
          ],
        ),
      ),
    );
  }
}

class ChangeNotifierPage extends StatefulWidget {
  const ChangeNotifierPage({super.key});

  @override
  State<ChangeNotifierPage> createState() => _ChangeNotifierPageState();
}

class _ChangeNotifierPageState extends State<ChangeNotifierPage> {
  final CourseProvider courseState = CourseProvider(
    CourseRepository(CourseService()),
  );

  final List<String> titles = const [
    'Git & GitHub',
    'Dart Fundamentals',
    'Flutter UI Fundamentals',
    'Navigation',
    'State Management',
  ];

  @override
  void dispose() {
    courseState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('ChangeNotifier'),
      body: ListenableBuilder(
        listenable: courseState,
        builder: (context, child) {
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('$studentId - $studentName'),
              ),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('Favorite: ${courseState.favoriteCount}'),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: titles.map((title) {
                    final isFav = courseState.isFavorite(title);
                    return ListTile(
                      title: Text(title),
                      trailing: IconButton(
                        onPressed: () => courseState.toggleFavorite(title),
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : Colors.grey,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ProviderDemoPage extends StatefulWidget {
  const ProviderDemoPage({super.key});

  @override
  State<ProviderDemoPage> createState() => _ProviderDemoPageState();
}

class _ProviderDemoPageState extends State<ProviderDemoPage> {
  int buildCount = 0;

  final List<String> titles = const [
    'Git & GitHub',
    'Dart Fundamentals',
    'Flutter UI Fundamentals',
    'Navigation',
    'State Management',
  ];

  @override
  Widget build(BuildContext context) {
    buildCount++;

    return Scaffold(
      appBar: debugBar('Provider'),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('$studentId - $studentName'),
          ),
          const FavoriteCountText(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Jumlah build halaman: $buildCount'),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: titles.map((title) {
                return ListTile(
                  title: Text(title),
                  trailing: IconButton(
                    onPressed: () {
                      context.read<CourseProvider>().toggleFavorite(title);
                    },
                    icon: Consumer<CourseProvider>(
                      builder: (context, provider, child) {
                        final isFav = provider.isFavorite(title);
                        return Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.red : Colors.grey,
                        );
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class FavoriteCountText extends StatelessWidget {
  const FavoriteCountText({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('Favorite: ${provider.favoriteCount}'),
    );
  }
}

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
              'Alur: Provider -> CourseRepository -> CourseService',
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

class DemoCourseRepository extends CourseRepository {
  final bool shouldFail;

  DemoCourseRepository({required this.shouldFail}) : super(CourseService());

  @override
  Future<List<Course>> getCourses() async {
    await Future.delayed(const Duration(seconds: 2));
    if (shouldFail) {
      throw Exception('Gagal memuat data course');
    }
    return super.getCourses();
  }
}

class AsyncStatePage extends StatefulWidget {
  const AsyncStatePage({super.key});

  @override
  State<AsyncStatePage> createState() => _AsyncStatePageState();
}

class _AsyncStatePageState extends State<AsyncStatePage> {
  bool shouldFail = false;
  int reloadKey = 0;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      key: ValueKey('$shouldFail-$reloadKey'),
      create: (_) =>
          CourseProvider(DemoCourseRepository(shouldFail: shouldFail))
            ..loadCourses(),
      child: Scaffold(
        appBar: debugBar('Async State'),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('$studentId - $studentName'),
            ),
            SwitchListTile(
              title: const Text('Simulasi error'),
              value: shouldFail,
              onChanged: (value) => setState(() => shouldFail = value),
            ),
            ElevatedButton(
              onPressed: () => setState(() => reloadKey++),
              child: const Text('Muat ulang'),
            ),
            const SizedBox(height: 8),
            const Expanded(child: AsyncStateView()),
          ],
        ),
      ),
    );
  }
}

class AsyncStateView extends StatelessWidget {
  const AsyncStateView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();

    if (provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Memuat data...'),
          ],
        ),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Terjadi kesalahan: ${provider.error}',
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      children: [
        Text('Berhasil memuat ${provider.courses.length} course'),
        Expanded(
          child: ListView(
            children: provider.courses.map((c) {
              return ListTile(
                dense: true,
                title: Text(c.title),
                subtitle: Text('${c.code} • ${c.credits} SKS • ${c.status}'),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
