import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/models/course.dart';
import 'package:flutter_ui_fundamentals/services/course_api_service.dart';
import 'package:flutter_ui_fundamentals/utils/error_handler.dart';
import 'package:flutter_ui_fundamentals/widgets/error_view.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('Tahap 17 - Error handling', () {
    test('Kasus A: HTTP 404 menghasilkan pesan informatif', () async {
      final client = MockClient(
        (_) async => http.Response('{"error":"Not Found"}', 404),
      );
      final service = CourseApiService('https://example.test', client: client);

      await expectLater(
        service.getCourses(),
        throwsA(
          predicate<Object>(
            (e) => e.toString().contains('HTTP 404'),
          ),
        ),
      );
    });

    test('Kasus B: ClientException & TimeoutException tidak crash', () async {
      final offlineClient = MockClient(
        (_) async => throw http.ClientException('Failed host lookup'),
      );
      final offlineService = CourseApiService(
        'https://example.test',
        client: offlineClient,
      );

      await expectLater(
        offlineService.getCourses(),
        throwsA(
          predicate<Object>(
            (e) => e.toString().contains('Tidak ada koneksi internet'),
          ),
        ),
      );

      expect(
        mapNetworkError(TimeoutException('timeout')),
        contains('timeout'),
      );
    });

    test('Kasus C: JSON mapping error & invalid JSON tertangani', () async {
      // Key 'code' diganti menjadi 'kode' -> TypeError saat cast as String
      expect(
        () => Course.fromJson({
          'id': 1,
          'kode': 'MOB01',
          'title': 'Git',
          'credits': 2,
        }),
        throwsA(isA<TypeError>()),
      );

      final brokenJsonClient = MockClient(
        (_) async => http.Response(
          '[{"id":1,"kode":"MOB01","title":"Git","credits":2}]',
          200,
        ),
      );
      final service = CourseApiService(
        'https://example.test',
        client: brokenJsonClient,
      );

      await expectLater(
        service.getCourses(),
        throwsA(
          predicate<Object>(
            (e) => e.toString().contains('Format field JSON tidak sesuai'),
          ),
        ),
      );
    });

    test('Kasus D: Supabase RLS / permission (42501) dipetakan', () {
      const error = PostgrestException(
        code: '42501',
        message: 'new row violates row-level security policy',
      );
      expect(mapPostgrestError(error), contains('policy keamanan (RLS)'));
    });

    test('Kasus E: Duplicate (23505) & check constraint (23514) dipetakan', () {
      const duplicateError = PostgrestException(
        code: '23505',
        message: 'duplicate key value violates unique constraint',
      );
      const checkError = PostgrestException(
        code: '23514',
        message: 'violates check constraint',
      );
      const notNullError = PostgrestException(
        code: '23502',
        message: 'null value violates not-null constraint',
      );

      expect(mapPostgrestError(duplicateError), contains('duplikat'));
      expect(mapPostgrestError(checkError), contains('validasi tabel'));
      expect(mapPostgrestError(notNullError), contains('tidak boleh kosong'));
    });

    testWidgets('ErrorView menampilkan pesan dan tombol Retry', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(
              title: 'HTTP 404',
              message: 'Endpoint tidak ditemukan (HTTP 404).',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.text('HTTP 404'), findsOneWidget);
      expect(
        find.text('Endpoint tidak ditemukan (HTTP 404).'),
        findsOneWidget,
      );
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(retried, isTrue);
    });
  });
}
