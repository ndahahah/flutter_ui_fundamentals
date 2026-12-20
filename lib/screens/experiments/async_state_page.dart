import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants.dart';
import '../../providers/course_provider.dart';
import '../../repositories/demo_course_repository.dart';
import '../../widgets/debug_bar.dart';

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
