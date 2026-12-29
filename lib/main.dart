import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'pages/auth_gate.dart';
import 'pages/supabase_setup_page.dart';
import 'services/cart_service.dart';
import 'services/supabase_cart_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
    );
    CartService.instance.configureRepository(SupabaseCartRepository());
  }

  runApp(ZNetShopApp(supabaseConfigured: SupabaseConfig.isConfigured));
}

class ZNetShopApp extends StatelessWidget {
  final bool supabaseConfigured;

  const ZNetShopApp({super.key, required this.supabaseConfigured});
=======
import 'pages/home_page.dart';

void main() {
  runApp(const ZNetShopApp());
}

class ZNetShopApp extends StatelessWidget {
  const ZNetShopApp({super.key});
>>>>>>> origin/master

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zapp Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          primary: Colors.blue,
          surface: Colors.white,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.white,
        ),
      ),
<<<<<<< HEAD
      home: supabaseConfigured ? const AuthGate() : const SupabaseSetupPage(),
=======
      home: const HomePage(),
>>>>>>> origin/master
    );
  }
}
