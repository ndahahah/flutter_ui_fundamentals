import 'package:flutter/material.dart';

import '../../constants.dart';
import '../../widgets/debug_bar.dart';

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
