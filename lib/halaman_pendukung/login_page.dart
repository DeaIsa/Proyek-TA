import 'package:flutter/material.dart';
import 'package:genzfin/halaman_pendukung/dashboard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:genzfin/alokasi/input_page.dart';
import 'package:genzfin/halaman_pendukung/dashboard.dart';

const Color kPrimaryGreen = Color(0xFF0A6847);
const Color kPrimaryGreenLight = Color(0xFF12A66E);
const Color kBorderColor = Color(0xFFE0E0E0);
const Color kHintColor = Color(0xFFBDBDBD);
const Color kFieldFill = Color(0xFFF4F6F5);
const Color kBackgroundSoft = Color(0xFFF7F9F8);

class LoginPage extends StatefulWidget {

  const LoginPage({super.key});

  @override
  State<LoginPage> createState() =>
      _LoginPageState();
}

class _LoginPageState
    extends State<LoginPage> {

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {

    _emailController.dispose();

    _passwordController.dispose();

    super.dispose();
  }

  Future<void> _handleLogin() async {

    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {

      _showSnackBar(
        "Email dan password tidak boleh kosong",
      );

      return;
    }

    setState(() {

      _isLoading = true;
    });

    try {

      final supabase =
          Supabase.instance.client;

      final AuthResponse res =
          await supabase.auth
              .signInWithPassword(

        email:
            _emailController.text
                .trim(),

        password:
            _passwordController.text
                .trim(),
      );

      if (res.user != null &&
          mounted) {

        final dataProfile =
            await supabase
                .from('profiles')
                .select(
                  'sudahalokasi',
                )
                .eq(
                  'id',
                  res.user!.id,
                )
                .maybeSingle();

        final bool sudahAlokasi =
            dataProfile?[
                    'sudahalokasi'] ??
                false;

        if (sudahAlokasi) {

 if (sudahAlokasi) {

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) =>
          const DashboardPage(),
    ),
  );

} else {

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) =>
          const InputPemasukanPage(),
    ),
  );
}

} else {

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) =>
          const InputPemasukanPage(),
    ),
  );
}
      }

    } on AuthException catch (e) {

      _showSnackBar(
        e.message,
      );

    } catch (e) {

      debugPrint(
        "Login Error: $e",
      );

      _showSnackBar(
        "Terjadi kesalahan koneksi",
      );

    } finally {

      if (mounted) {

        setState(() {

          _isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(
    String message,
  ) {

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(

        content: Text(message),

        backgroundColor: Colors.red,

        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: kBackgroundSoft,
      body: Stack(
        children: [
          // ── Dekorasi lengkung gradient di bagian atas ──
          Container(
            height: size.height * 0.32,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kPrimaryGreen, kPrimaryGreenLight],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),
          // Bulatan dekoratif transparan
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            top: 60,
            left: -50,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.07),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  // ── Logo + brand ──
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.35), width: 1),
                        ),
                        child: const Icon(
                          Icons.savings_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Finance Manager',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Selamat Datang\nKembali 👋',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Masuk untuk melanjutkan ke akunmu.',
                    style: TextStyle(
                        fontSize: 15, color: Colors.white.withOpacity(0.85)),
                  ),
                  const SizedBox(height: 24),

                  // ── Kartu form melayang ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: kPrimaryGreen.withOpacity(0.10),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextField(
                          label: 'Email',
                          hint: 'email@example.com',
                          keyboardType: TextInputType.emailAddress,
                          controller: _emailController,
                          icon: Icons.mail_outline_rounded,
                        ),
                        const SizedBox(height: 18),
                        _buildTextField(
                          label: 'Password',
                          hint: 'Kata sandi Anda',
                          isPassword: true,
                          controller: _passwordController,
                          icon: Icons.lock_outline_rounded,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {}, // Dipertahankan existing (kosong)
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Lupa Kata Sandi?',
                              style: TextStyle(
                                color: kPrimaryGreen,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryGreen,
                              disabledBackgroundColor:
                              kPrimaryGreen.withOpacity(0.6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 4,
                              shadowColor: kPrimaryGreen.withOpacity(0.4),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.4,
                              ),
                            )
                                : const Text(
                              'Masuk',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Belum punya akun ──
                  Center(
                    child: RichText(
                      text: TextSpan(
                        text: 'Belum punya akun? ',
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 14.5),
                        children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: GestureDetector(
                              onTap: () =>
                                  Navigator.pushNamed(context, '/registrasi'),
                              child: const Text(
                                'Buat Akun Baru',
                                style: TextStyle(
                                  color: kPrimaryGreen,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    IconData? icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword ? _obscurePassword : false,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: kHintColor, fontSize: 14.5),
            filled: true,
            fillColor: kFieldFill,
            prefixIcon: icon != null
                ? Icon(icon, color: kPrimaryGreen.withOpacity(0.8), size: 20)
                : null,
            suffixIcon: isPassword
                ? IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.grey.shade500,
                size: 20,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            )
                : null,
            contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kPrimaryGreen, width: 1.6),
            ),
          ),
        ),
      ],
    );
  }
}