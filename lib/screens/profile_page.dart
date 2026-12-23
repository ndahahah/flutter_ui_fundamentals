import 'package:flutter/material.dart';

import '../constants.dart';
import 'experiments/async_state_page.dart';
import 'experiments/change_notifier_page.dart';
import 'experiments/course_model_page.dart';
import 'experiments/debug_challenge_page.dart';
import 'experiments/error_security_lab_page.dart';
import 'experiments/favorite_experiment_page.dart';
import 'experiments/http_get_page.dart';
import 'experiments/provider_demo_page.dart';
import 'experiments/state_debug_page.dart';
import 'experiments/value_notifier_page.dart';
import 'feedback_form_page.dart';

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
                  MaterialPageRoute(builder: (_) => const DebugChallengePage()),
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
                  MaterialPageRoute(builder: (_) => const ValueNotifierPage()),
                );
              },
              child: const Text('Eksperimen ValueNotifier'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChangeNotifierPage()),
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
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StateDebugPage()),
                );
              },
              child: const Text('Debugging State'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HttpGetPage()),
                );
              },
              child: const Text('Eksperimen HTTP GET'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ErrorSecurityLabPage(),
                  ),
                );
              },
              icon: const Icon(Icons.shield_outlined),
              label: const Text('Uji Error Handling (Tahap 17)'),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
