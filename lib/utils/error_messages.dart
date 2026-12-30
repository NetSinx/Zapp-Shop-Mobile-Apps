import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/amazon_api_service.dart';

/// Mengubah berbagai exception teknis (Supabase Auth, Postgrest, jaringan, dll.)
/// menjadi kalimat bahasa Indonesia yang mudah dipahami pengguna.
String friendlyErrorMessage(Object error) {
  if (error is ApiException) {
    return error.message;
  }

  if (error is TimeoutException) {
    return 'Koneksi ke server terlalu lama. Silakan coba lagi.';
  }

  if (error is AuthRetryableFetchException || error is http.ClientException) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.';
  }

  if (error is AuthException) {
    return _mapAuthError(error);
  }

  if (error is PostgrestException) {
    return _mapPostgrestError(error);
  }

  if (error is StateError) {
    final msg = error.message.trim();
    if (msg.isNotEmpty) return msg;
  }

  final lower = error.toString().toLowerCase();
  if (lower.contains('socketexception') ||
      lower.contains('failed host lookup') ||
      lower.contains('failed to fetch') ||
      lower.contains('xmlhttprequest') ||
      lower.contains('network')) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.';
  }

  return 'Terjadi kesalahan. Silakan coba beberapa saat lagi.';
}

String _mapAuthError(AuthException error) {
  final code = (error.code ?? '').toLowerCase();
  final msg = error.message.toLowerCase();
  final status = error.statusCode;

  if (code == 'invalid_credentials' ||
      msg.contains('invalid login credentials')) {
    return 'Email atau kata sandi salah. Silakan periksa kembali.';
  }

  if (code == 'email_not_confirmed' || msg.contains('email not confirmed')) {
    return 'Email belum diverifikasi. Silakan masukkan PIN verifikasi yang dikirim ke email Anda.';
  }

  if (code == 'user_already_exists' ||
      code == 'email_exists' ||
      msg.contains('user already registered') ||
      msg.contains('already exists')) {
    return 'Email ini sudah terdaftar. Silakan masuk atau gunakan menu Lupa kata sandi.';
  }

  if (code == 'otp_expired' ||
      code == 'otp_disabled' ||
      msg.contains('token has expired') ||
      msg.contains('expired or is invalid') ||
      msg.contains('invalid otp') ||
      msg.contains('invalid token')) {
    return 'PIN verifikasi salah atau sudah kedaluwarsa. Silakan kirim ulang kode baru.';
  }

  if (status == '429' ||
      code.contains('rate_limit') ||
      msg.contains('rate limit') ||
      msg.contains('only request this after') ||
      msg.contains('too many requests')) {
    return 'Terlalu banyak percobaan. Mohon tunggu sebentar lalu coba lagi.';
  }

  if (code == 'weak_password' ||
      msg.contains('password should be at least')) {
    return 'Kata sandi terlalu pendek atau lemah. Gunakan minimal 6 karakter.';
  }

  if (code == 'same_password' ||
      msg.contains('new password should be different')) {
    return 'Kata sandi baru tidak boleh sama dengan kata sandi sebelumnya.';
  }

  if (code == 'user_not_found' || msg.contains('user not found')) {
    return 'Akun dengan email tersebut tidak ditemukan.';
  }

  if (code == 'validation_failed' ||
      msg.contains('unable to validate email') ||
      msg.contains('invalid format')) {
    return 'Format email atau data yang dimasukkan tidak valid.';
  }

  if (code == 'session_expired' ||
      code == 'refresh_token_not_found' ||
      msg.contains('session expired')) {
    return 'Sesi login Anda telah berakhir. Silakan masuk kembali.';
  }

  if (msg.contains('failed to fetch') ||
      msg.contains('socketexception') ||
      msg.contains('network')) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.';
  }

  return 'Gagal memproses akun Anda. Silakan periksa data lalu coba lagi.';
}

String _mapPostgrestError(PostgrestException error) {
  final code = (error.code ?? '').toUpperCase();
  if (code == '42501') {
    return 'Sesi Anda tidak memiliki izin untuk aksi ini. Silakan keluar lalu masuk kembali.';
  }
  if (code == '42P01' || code == 'PGRST205') {
    return 'Tabel database belum tersedia di server. Silakan jalankan skema SQL terlebih dahulu.';
  }
  if (code == '23505') {
    return 'Data ini sudah tersimpan sebelumnya.';
  }
  return 'Gagal menyinkronkan data dengan server. Silakan coba lagi.';
}
