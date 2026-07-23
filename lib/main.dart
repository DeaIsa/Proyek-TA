import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'halaman_pendukung/login_page.dart';
import 'halaman_pendukung/regist_page.dart';
import 'halaman_pendukung/admin_login_page.dart';
import 'package:finance_manager_ta/investasi/admin_investasi/admin_dashboard_page.dart';
import 'package:finance_manager_ta/halaman_pendukung/dashboard.dart';
import 'package:finance_manager_ta/halaman_pendukung/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zsdztnzlfhgnltrsuwji.supabase.co',
    anonKey: 'sb_publishable_1EkxvVVVeHbpIJNplIvMLQ_S7Vp8NTJ',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder ini yang bikin ganti tema (dark/light) di halaman
    // profil langsung ke-apply ke seluruh aplikasi.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeController.lightTheme,
          darkTheme: ThemeController.darkTheme,
          initialRoute: '/',
          routes: {
            '/': (context) => const LoginPage(),
            '/login': (context) => const LoginPage(),
            '/registrasi': (context) => const RegistrasiPage(),
            '/admin-login': (context) => const AdminLoginPage(),
            '/admin-dashboard': (context) => const AdminDashboardPage(),
            '/dashboard': (context) => const DashboardPage(),
          },
        );
      },
    );
  }
}