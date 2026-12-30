import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/cart_service.dart';
import '../utils/error_messages.dart';
import 'home_page.dart';
import 'login_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Session? _session;
  StreamSubscription<AuthState>? _authSubscription;
  bool _isLoadingCart = false;
  String? _cartError;

  @override
  void initState() {
    super.initState();
    final client = Supabase.instance.client;
    _session = client.auth.currentSession;
    if (_session != null) {
      _isLoadingCart = true;
      unawaited(_loadCart(_session!.user.id));
    }
    _authSubscription = client.auth.onAuthStateChange.listen(
      _onAuthStateChanged,
      onError: (Object error, StackTrace stackTrace) {
        if (!mounted) return;
        setState(() {
          _cartError = friendlyErrorMessage(error);
          _isLoadingCart = false;
        });
      },
    );
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _onAuthStateChanged(AuthState state) {
    final nextSession = state.session;
    if (nextSession?.user.id == _session?.user.id) return;

    if (nextSession == null) {
      CartService.instance.clearForSignOut();
      setState(() {
        _session = null;
        _isLoadingCart = false;
        _cartError = null;
      });
      return;
    }

    setState(() {
      _session = nextSession;
      _isLoadingCart = true;
      _cartError = null;
    });
    unawaited(_loadCart(nextSession.user.id));
  }

  Future<void> _loadCart(String userId) async {
    try {
      await CartService.instance.loadForUser(userId);
      if (!mounted || _session?.user.id != userId) return;
      setState(() {
        _isLoadingCart = false;
        _cartError = null;
      });
    } catch (error) {
      if (!mounted || _session?.user.id != userId) return;
      setState(() {
        _isLoadingCart = false;
        _cartError = friendlyErrorMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_session == null) return const LoginPage();

    if (_isLoadingCart) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_cartError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Memuat Keranjang')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_cartError!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    setState(() {
                      _isLoadingCart = true;
                      _cartError = null;
                    });
                    unawaited(_loadCart(_session!.user.id));
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const HomePage();
  }
}
