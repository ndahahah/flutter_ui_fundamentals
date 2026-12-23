import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Mengubah error jaringan, HTTP, parsing JSON, dan Supabase menjadi pesan
/// informatif yang aman ditampilkan ke pengguna tanpa membocorkan credential.
String mapNetworkError(Object error, {String fallback = 'Terjadi kesalahan'}) {
  if (error is TimeoutException) {
    return 'Koneksi timeout. Periksa jaringan internet lalu coba lagi.';
  }

  if (error is http.ClientException) {
    return 'Tidak ada koneksi internet atau server tidak dapat dijangkau.';
  }

  if (error is FormatException) {
    return 'Format data JSON dari server tidak valid.';
  }

  if (error is TypeError) {
    return 'Format field JSON tidak sesuai (gagal mapping ke model Course).';
  }

  if (error is PostgrestException) {
    return mapPostgrestError(error, fallback: fallback);
  }

  if (error is AuthException) {
    return 'Izin atau autentikasi tidak valid. Silakan coba lagi.';
  }

  final text = error.toString();
  final lower = text.toLowerCase();
  if (error.runtimeType.toString() == 'SocketException' ||
      lower.contains('socketexception') ||
      lower.contains('failed host lookup') ||
      lower.contains('network is unreachable') ||
      lower.contains('connection refused') ||
      lower.contains('connection reset')) {
    return 'Tidak ada koneksi internet atau server tidak dapat dijangkau.';
  }

  final cleaned = text.replaceFirst('Exception: ', '').trim();
  return cleaned.isEmpty ? fallback : cleaned;
}

String mapHttpStatusError(
  int statusCode, {
  String? serverMessage,
  String fallback = 'Permintaan ke server gagal',
}) {
  if (statusCode == 404) {
    return 'Endpoint tidak ditemukan (HTTP 404). Periksa kembali URL API.';
  }
  if (statusCode == 401 || statusCode == 403) {
    return 'Akses ditolak (HTTP $statusCode). Anda tidak memiliki izin.';
  }
  if (statusCode >= 500) {
    return 'Server sedang bermasalah (HTTP $statusCode). Coba beberapa saat lagi.';
  }
  if (serverMessage != null && serverMessage.trim().isNotEmpty) {
    return serverMessage.trim();
  }
  return '$fallback (HTTP $statusCode)';
}

String mapPostgrestError(
  PostgrestException error, {
  String fallback = 'Permintaan ke database gagal',
}) {
  switch (error.code) {
    case '42501':
      return 'Akses ditolak oleh policy keamanan (RLS).';
    case 'PGRST301':
    case 'PGRST302':
      return 'Izin akses tidak valid atau sesi tidak sah.';
    case '23505':
      return 'Data duplikat: kode course sudah dipakai.';
    case '23514':
      return 'Data tidak memenuhi aturan validasi tabel.';
    case '23502':
      return 'Data wajib tidak boleh kosong.';
    case '22P02':
      return 'Format tipe data tidak valid.';
    default:
      final msg = error.message.trim();
      final lower = msg.toLowerCase();
      if (lower.contains('row-level security')) {
        return 'Akses ditolak oleh policy keamanan (RLS).';
      }
      return msg.isEmpty ? fallback : msg;
  }
}

void logSafeError(String context, Object error) {
  if (kDebugMode) {
    debugPrint('[$context] ${error.runtimeType}: $error');
  }
}
