import 'package:flutter/material.dart';

import '../constants.dart';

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
