import 'package:flutter/material.dart';

import '../../constants.dart';
import '../../widgets/debug_bar.dart';

const String longText =
    '$studentId - $studentName - teks sangat panjang sekali agar melebihi lebar layar perangkat ini';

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
