import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:genzfin/transaksi/providers/transaksi_provider.dart';
import 'package:genzfin/anggaran/providers/anggaran_provider.dart';
import 'package:genzfin/anggaran/providers/detail_anggaran_provider.dart';
import 'package:genzfin/tabungan/providers/tabungan_provider.dart';
import 'package:genzfin/halaman_pendukung/login_page.dart';
import 'package:genzfin/halaman_pendukung/regist_page.dart';
import 'package:genzfin/halaman_pendukung/dashboard.dart';
import 'package:genzfin/transaksi/transaksi_page.dart';
import 'package:genzfin/transaksi/nlp/slang_normalizer.dart';
import 'package:genzfin/transaksi/services/stopwords_service.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_kategori.dart';
import 'package:genzfin/investasi/admin_investasi/admin_dashoard_page.dart';
import 'package:genzfin/halaman_pendukung/admin_login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://wzqdcvuwkcsiuwvwflkd.supabase.co',
    anonKey:
        'sb_publishable_z3ugeG7IcYzoBv8StYrpLQ_OJQGR-aJ',
  );
  // Load kamus
  await SlangNormalizer.loadKamus();
  await StopwordService.loadStopwords();
  await EkstrakKategori.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TransaksiProvider(),
        ),

        ChangeNotifierProvider(create: (_) => AnggaranProvider(),
        ),

        ChangeNotifierProvider(create: (_) => DetailAnggaranProvider(),
        ),
        ChangeNotifierProvider(create: (_) => TabunganProvider(),),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        title: 'GenZFin',

        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor:
              const Color(0xFFF6FDF9),
        ),

        home: const LoginPage(),

        routes: {
          '/login': (_) => const LoginPage(),
          '/registrasi': (_) => const RegistrasiPage(),
          '/admin-login': (context) => const AdminLoginPage(),
          '/admin-dashboard': (context) => const AdminDashboardPage(),
          '/dashboard': (_) => const DashboardPage(),
          '/transaksi': (_) => const TransaksiPage(),
          '/profile': (_) => const Placeholder(),
        },
      ),
    );
  }
}