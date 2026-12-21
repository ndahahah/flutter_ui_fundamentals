import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants.dart';
import '../../models/course.dart';
import '../../providers/course_provider.dart';
import '../../repositories/course_repository.dart';
import '../../services/course_api_service.dart';
import '../../widgets/debug_bar.dart';
import 'async_state_page.dart';

class DebugCounter extends ChangeNotifier {
  int value = 0;
  bool notifyEnabled;

  DebugCounter({this.notifyEnabled = true});

  void increment() {
    value++;
    if (notifyEnabled) notifyListeners();
  }
}

class FailingCourseApiService extends CourseApiService {
  FailingCourseApiService() : super(apiBaseUrl);

  @override
  Future<List<Course>> getCourses() async {
    throw Exception('CourseApiService gagal mengambil data');
  }
}

class StateDebugPage extends StatelessWidget {
  const StateDebugPage({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    return Scaffold(
      appBar: debugBar('Debugging State'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('$studentId - $studentName'),
          const SizedBox(height: 12),
          ListTile(
            title: const Text('notifyListeners hilang'),
            onTap: () => open(const NotifyDebugPage()),
          ),
          ListTile(
            title: const Text('Context di atas Provider'),
            onTap: () => open(const ProviderContextPage()),
          ),
          ListTile(
            title: const Text('Error pada service'),
            onTap: () => open(const ServiceErrorPage()),
          ),
          ListTile(
            title: const Text('setState setelah async'),
            onTap: () => open(const MountedDebugPage()),
          ),
        ],
      ),
    );
  }
}

class NotifyDebugPage extends StatefulWidget {
  const NotifyDebugPage({super.key});

  @override
  State<NotifyDebugPage> createState() => _NotifyDebugPageState();
}

class _NotifyDebugPageState extends State<NotifyDebugPage> {
  final DebugCounter counter = DebugCounter(notifyEnabled: false);

  @override
  void dispose() {
    counter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('notifyListeners'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('$studentId - $studentName'),
            SwitchListTile(
              title: const Text('notifyListeners() aktif (diperbaiki)'),
              value: counter.notifyEnabled,
              onChanged: (value) => setState(() => counter.notifyEnabled = value),
            ),
            ListenableBuilder(
              listenable: counter,
              builder: (context, child) {
                return Text(
                  'Nilai di UI: ${counter.value}',
                  style: const TextStyle(fontSize: 20),
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: counter.increment,
                  child: const Text('+'),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Nilai sebenarnya di notifier: ${counter.value}',
                        ),
                      ),
                    );
                  },
                  child: const Text('Cek nilai asli'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProviderContextPage extends StatefulWidget {
  const ProviderContextPage({super.key});

  @override
  State<ProviderContextPage> createState() => _ProviderContextPageState();
}

class _ProviderContextPageState extends State<ProviderContextPage> {
  String message = 'Belum ada percobaan';

  void tryRead(BuildContext ctx) {
    try {
      final counter = ctx.read<DebugCounter>();
      counter.increment();
      setState(() => message = 'Berhasil: nilai counter ${counter.value}');
    } catch (e) {
      setState(() => message = 'Gagal: ${e.toString().split('\n').first}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DebugCounter(),
      child: Builder(
        builder: (innerContext) {
          return Scaffold(
            appBar: debugBar('Context dan Provider'),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('$studentId - $studentName'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => tryRead(context),
                    child: const Text('Baca dari context di atas Provider'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => tryRead(innerContext),
                    child: const Text('Baca dari context di bawah Provider'),
                  ),
                  const SizedBox(height: 16),
                  Text(message),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ServiceErrorPage extends StatefulWidget {
  const ServiceErrorPage({super.key});

  @override
  State<ServiceErrorPage> createState() => _ServiceErrorPageState();
}

class _ServiceErrorPageState extends State<ServiceErrorPage> {
  bool shouldFail = true;
  int reloadKey = 0;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      key: ValueKey('$shouldFail-$reloadKey'),
      create: (_) => CourseProvider(
        CourseRepository(
          shouldFail
              ? FailingCourseApiService()
              : CourseApiService(apiBaseUrl),
        ),
      )..loadCourses(),
      child: Scaffold(
        appBar: debugBar('Error pada Service'),
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('$studentId - $studentName'),
            ),
            SwitchListTile(
              title: const Text('Service gagal'),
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

class MountedDebugPage extends StatefulWidget {
  const MountedDebugPage({super.key});

  @override
  State<MountedDebugPage> createState() => _MountedDebugPageState();
}

class _MountedDebugPageState extends State<MountedDebugPage> {
  bool checkMounted = false;
  bool isSaving = false;
  String status = 'Belum disimpan';

  Future<void> save() async {
    setState(() {
      isSaving = true;
      status = 'Menyimpan...';
    });

    await Future.delayed(const Duration(seconds: 2));
    debugPrint('Simpan selesai, mounted = $mounted');

    if (checkMounted && !mounted) return;

    setState(() {
      isSaving = false;
      status = 'Tersimpan';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('setState setelah async'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('$studentId - $studentName'),
            SwitchListTile(
              title: const Text('Periksa mounted (diperbaiki)'),
              value: checkMounted,
              onChanged: (value) => setState(() => checkMounted = value),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: isSaving ? null : save,
              child: const Text('Simpan (2 detik)'),
            ),
            const SizedBox(height: 12),
            Text('Status: $status'),
            const SizedBox(height: 12),
            const Text(
              'Tekan Simpan, lalu langsung kembali. Lihat Debug Console.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
