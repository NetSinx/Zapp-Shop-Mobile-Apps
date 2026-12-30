import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';
import '../utils/error_messages.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();
  final _authService = AuthService();

  bool _isRegistering = false;
  bool _awaitingSignUpVerification = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      if (_isRegistering) {
        final response = await _authService.signUp(
          email: email,
          password: password,
        );
        if (response.session == null && mounted) {
          setState(() {
            _awaitingSignUpVerification = true;
            _otpController.clear();
            _infoMessage =
                'PIN verifikasi telah dikirim ke $email. Masukkan PIN dari email Anda untuk mengaktifkan akun.';
          });
        }
      } else {
        await _authService.signIn(email: email, password: password);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = friendlyErrorMessage(error);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _verifySignUpOtp() async {
    if (!_otpFormKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      await _authService.verifySignUpOtp(
        email: _emailController.text.trim(),
        token: _otpController.text.trim(),
      );
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = friendlyErrorMessage(error);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _resendSignUpOtp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    try {
      await _authService.resendSignUpOtp(email: _emailController.text.trim());
      if (mounted) {
        setState(() {
          _infoMessage =
              'PIN verifikasi baru telah dikirim ulang ke ${_emailController.text.trim()}.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = friendlyErrorMessage(error);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _openForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ForgotPasswordPage(
          initialEmail: _emailController.text.trim(),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Center(
      child: Container(
        width: 92,
        height: 92,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Image.asset(
            'assets/images/zapp_logo.png',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: Colors.blue,
              child: const Icon(
                Icons.shopping_bag_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Zapp Shop')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _awaitingSignUpVerification
                    ? _buildOtpVerificationForm(theme, colorScheme)
                    : _buildAuthForm(theme, colorScheme),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOtpVerificationForm(ThemeData theme, ColorScheme colorScheme) {
    return Form(
      key: _otpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLogo(),
          const SizedBox(height: 16),
          Text(
            'Verifikasi Email',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Masukkan PIN verifikasi yang dikirim ke\n${_emailController.text.trim()}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 8,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 6,
            ),
            decoration: const InputDecoration(
              labelText: 'PIN Verifikasi Email',
              hintText: '••••',
              counterText: '',
              prefixIcon: Icon(Icons.verified_user_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (!AuthService.isValidEmailPin(value ?? '')) {
                return 'Masukkan PIN verifikasi dari email (4–8 digit)';
              }
              return null;
            },
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: TextStyle(color: colorScheme.error),
            ),
          ],
          if (_infoMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _infoMessage!,
              style: TextStyle(color: colorScheme.primary),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _isLoading ? null : _verifySignUpOtp,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Verifikasi & Masuk'),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        setState(() {
                          _awaitingSignUpVerification = false;
                          _errorMessage = null;
                          _infoMessage = null;
                        });
                      },
                child: const Text('Kembali'),
              ),
              TextButton(
                onPressed: _isLoading ? null : _resendSignUpOtp,
                child: const Text('Kirim Ulang PIN'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAuthForm(ThemeData theme, ColorScheme colorScheme) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLogo(),
          const SizedBox(height: 16),
          Text(
            _isRegistering ? 'Buat Akun Zapp Shop' : 'Selamat Datang',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isRegistering
                ? 'Daftar untuk menyimpan keranjang & histori belanja Anda'
                : 'Masuk dengan email & kata sandi Anda',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final email = value?.trim() ?? '';
              if (email.isEmpty || !email.contains('@')) {
                return 'Masukkan alamat email yang valid';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction:
                _isRegistering ? TextInputAction.next : TextInputAction.done,
            autofillHints: _isRegistering
                ? const [AutofillHints.newPassword]
                : const [AutofillHints.password],
            onFieldSubmitted: _isRegistering ? null : (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Kata sandi',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscurePassword
                    ? 'Tampilkan kata sandi'
                    : 'Sembunyikan kata sandi',
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if ((value ?? '').length < 6) {
                return 'Kata sandi minimal 6 karakter';
              }
              return null;
            },
          ),
          if (_isRegistering) ...[
            const SizedBox(height: 14),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Konfirmasi kata sandi',
                prefixIcon: Icon(Icons.lock_outline_rounded),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if ((value ?? '').length < 6) {
                  return 'Konfirmasi kata sandi minimal 6 karakter';
                }
                if (value != _passwordController.text) {
                  return 'Konfirmasi kata sandi tidak cocok';
                }
                return null;
              },
            ),
          ] else ...[
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isLoading ? null : _openForgotPassword,
                child: const Text('Lupa kata sandi?'),
              ),
            ),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: TextStyle(color: colorScheme.error),
            ),
          ],
          if (_infoMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _infoMessage!,
              style: TextStyle(color: colorScheme.primary),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _isLoading ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_isRegistering ? 'Daftar & Kirim Verifikasi' : 'Masuk'),
          ),
          TextButton(
            onPressed: _isLoading
                ? null
                : () {
                    setState(() {
                      _isRegistering = !_isRegistering;
                      _passwordController.clear();
                      _confirmPasswordController.clear();
                      _errorMessage = null;
                      _infoMessage = null;
                    });
                  },
            child: Text(
              _isRegistering
                  ? 'Sudah punya akun? Masuk'
                  : 'Belum punya akun? Daftar',
            ),
          ),
        ],
      ),
    );
  }
}
