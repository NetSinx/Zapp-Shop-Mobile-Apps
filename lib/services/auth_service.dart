import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  AuthService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static bool isValidEmailPin(String code) {
    final trimmed = code.trim();
    return RegExp(r'^\d{4,8}$').hasMatch(trimmed);
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
    );
  }

  Future<AuthResponse> verifySignUpOtp({
    required String email,
    required String token,
  }) {
    return _client.auth.verifyOTP(
      email: email.trim(),
      token: token.trim(),
      type: OtpType.signup,
    );
  }

  Future<ResendResponse> resendSignUpOtp({required String email}) {
    return _client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
    );
  }

  Future<void> sendResetPasswordOtp({required String email}) {
    return _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> verifyResetOtpAndUpdatePassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    await _client.auth.verifyOTP(
      email: email.trim(),
      token: token.trim(),
      type: OtpType.recovery,
    );
    await _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  Future<void> signOut() => _client.auth.signOut();
}
