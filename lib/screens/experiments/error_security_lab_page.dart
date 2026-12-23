import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../constants.dart';
import '../../models/course.dart';
import '../../services/course_api_service.dart';
import '../../services/course_supabase_service.dart';
import '../../utils/error_handler.dart';
import '../../widgets/debug_bar.dart';
import '../../widgets/error_view.dart';

class ErrorSecurityLabPage extends StatefulWidget {
  const ErrorSecurityLabPage({super.key});

  @override
  State<ErrorSecurityLabPage> createState() => _ErrorSecurityLabPageState();
}

class _ErrorSecurityLabPageState extends State<ErrorSecurityLabPage> {
  static const String _wrongEndpointBaseUrl =
      'https://course-api-pearl.vercel.app/salah';
  static const String _unreachableBaseUrl = 'https://tidak-ada-koneksi.invalid';

  String? _activeCase;
  Future<String> Function()? _lastAction;
  bool _isLoading = false;
  String? _errorTitle;
  String? _errorMessage;
  String? _technicalDetail;
  String? _successMessage;

  Future<void> _runCase(String caseKey, Future<String> Function() action) async {
    setState(() {
      _activeCase = caseKey;
      _lastAction = action;
      _isLoading = true;
      _errorTitle = null;
      _errorMessage = null;
      _technicalDetail = null;
      _successMessage = null;
    });

    try {
      final result = await action();
      if (!mounted) return;
      setState(() {
        _successMessage = result;
      });
    } catch (e) {
      logSafeError('ErrorSecurityLab.$caseKey', e);
      if (!mounted) return;
      setState(() {
        _errorTitle = 'Hasil $caseKey';
        _errorMessage = mapNetworkError(e);
        _technicalDetail = '${e.runtimeType}: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _runCaseA() {
    return _runCase('Kasus A - HTTP 404', () async {
      final courses = await CourseApiService(
        _wrongEndpointBaseUrl,
      ).getCourses();
      return 'Tidak terjadi error. Ditemukan ${courses.length} course.';
    });
  }

  Future<void> _runCaseB() {
    return _runCase('Kasus B - Tidak Ada Internet', () async {
      final courses = await CourseApiService(_unreachableBaseUrl).getCourses();
      return 'Terhubung. Ditemukan ${courses.length} course.';
    });
  }

  Future<void> _runCaseC() {
    return _runCase('Kasus C - JSON Mapping Error', () async {
      // Key 'code' sengaja diganti menjadi 'kode' untuk mengamati TypeError.
      final brokenJson = <String, dynamic>{
        'id': 99,
        'kode': 'MOB99',
        'title': 'Simulasi Mapping Error',
        'credits': 3,
        'status': 'planned',
      };
      final course = Course.fromJson(brokenJson);
      return 'Berhasil parse: ${course.code}';
    });
  }

  Future<void> _runCaseD({required bool live}) {
    return _runCase('Kasus D - Supabase RLS / Permission', () async {
      if (live) {
        final courses = await CourseSupabaseService().getCourses();
        return 'Policy mengizinkan SELECT (${courses.length} course). '
            'Nonaktifkan policy SELECT di Supabase untuk menguji penolakan RLS.';
      }
      throw const PostgrestException(
        code: '42501',
        message: 'new row violates row-level security policy for table "courses"',
      );
    });
  }

  Future<void> _runCaseE({required String code}) {
    return _runCase('Kasus E - Duplicate / Invalid Data', () async {
      if (code == '23505') {
        throw const PostgrestException(
          code: '23505',
          message:
              'duplicate key value violates unique constraint "courses_code_key"',
        );
      }
      throw const PostgrestException(
        code: '23514',
        message:
            'new row for relation "courses" violates check constraint "courses_credits_check"',
      );
    });
  }

  void _retryActiveCase() {
    final activeCase = _activeCase;
    final lastAction = _lastAction;
    if (activeCase != null && lastAction != null) {
      _runCase(activeCase, lastAction);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: debugBar('Uji Error Handling (Tahap 17)'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('$studentId - $studentName'),
          const SizedBox(height: 8),
          Text(
            'Halaman ini menguji error handling tanpa menampilkan credential, '
            'token, atau service_role key.',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton(
                onPressed: _isLoading ? null : _runCaseA,
                child: const Text('A: HTTP 404'),
              ),
              ElevatedButton(
                onPressed: _isLoading ? null : _runCaseB,
                child: const Text('B: Offline / Host Gagal'),
              ),
              ElevatedButton(
                onPressed: _isLoading ? null : _runCaseC,
                child: const Text('C: JSON Mapping Error'),
              ),
              ElevatedButton(
                onPressed: _isLoading ? null : () => _runCaseD(live: false),
                child: const Text('D: Simulasi RLS (42501)'),
              ),
              OutlinedButton(
                onPressed: _isLoading ? null : () => _runCaseD(live: true),
                child: const Text('D: Cek SELECT Live'),
              ),
              ElevatedButton(
                onPressed: _isLoading ? null : () => _runCaseE(code: '23505'),
                child: const Text('E: Duplicate (23505)'),
              ),
              OutlinedButton(
                onPressed: _isLoading ? null : () => _runCaseE(code: '23514'),
                child: const Text('E: Constraint (23514)'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _buildResult(),
          ),
          const SizedBox(height: 16),
          const Text(
            'Catatan Keamanan:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            '• Client hanya memakai publishable/anon key.\n'
            '• RLS/policy di Supabase adalah lapisan keamanan backend.\n'
            '• Validasi UI hanya membantu UX, bukan pengganti validasi/authorization backend.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Column(
        children: [
          ErrorView(
            title: _errorTitle ?? 'Terjadi Kesalahan',
            message: _errorMessage!,
            onRetry: _retryActiveCase,
          ),
          if (_technicalDetail != null) ...[
            const Divider(),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Detail teknis (tanpa credential):\n$_technicalDetail',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade700,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ],
      );
    }

    if (_successMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(child: Text(_successMessage!)),
          ],
        ),
      );
    }

    return const Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        'Pilih salah satu skenario di atas untuk menguji error handling.',
        textAlign: TextAlign.center,
      ),
    );
  }
}
