import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants.dart';
import '../../providers/course_provider.dart';
import '../../widgets/debug_bar.dart';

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
