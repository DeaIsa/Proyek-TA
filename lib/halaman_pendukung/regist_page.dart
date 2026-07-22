import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const Color kPrimaryGreen = Color(0xFF0A6847);
const Color kPrimaryGreenLight = Color(0xFF12A66E);
const Color kBorderColor = Color(0xFFE0E0E0);
const Color kHintColor = Color(0xFFBDBDBD);
const Color kFieldFill = Color(0xFFF4F6F5);
const Color kBackgroundSoft = Color(0xFFF7F9F8);

class RegistrasiPage
    extends StatefulWidget {

  const RegistrasiPage({
    super.key,
  });

  @override
  State<RegistrasiPage> createState() =>
      _RegistrasiPageState();
}

class _RegistrasiPageState
    extends State<RegistrasiPage> {

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  Future<void> _handleSignUp() async {

    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController
            .text
            .isEmpty) {

      _showSnackBar(
        "Mohon lengkapi semua data.",
        isError: true,
      );

      return;
    }

    if (_passwordController.text !=
        _confirmPasswordController
            .text) {

      _showSnackBar(
        "Password tidak cocok.",
        isError: true,
      );

      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {

      final supabase =
          Supabase.instance.client;

      // REGISTER AUTH
      final AuthResponse res =
          await supabase.auth.signUp(

        email:
            _emailController.text.trim(),

        password:
            _passwordController.text
                .trim(),

        data: {
          'fullname':
              _nameController.text.trim(),
        },
      );

      if (res.user != null) {

        // final userId =
        //     res.user!.id;

        // // INSERT PROFILE
        // await supabase
        //     .from('profiles')
        //     .insert({

        //   'id': userId,

        //   'fullname':
        //       _nameController.text
        //           .trim(),

        //   'email':
        //       _emailController.text
        //           .trim(),

        //   'sudahalokasi': false,
        // });

        // // INSERT ANGGARAN
        // await supabase
        //     .from('anggaran')
        //     .insert({

        //   'userid': userId,

        //   'saldoprimer': 0,

        //   'saldosekunder': 0,
        // });

        // // INSERT TABUNGAN AWAL (skema baru)
        // await supabase
        //     .from('tabungan')
        //     .insert({

        //   'user_id': userId,

        //   'jenis_tabungan': 'investasi',

        //   'nama_tabungan':
        //       'Tabungan Investasi (20%)',

        //   'saldo': 0,

        //   'target_nominal': 0,

        //   'status': 'aktif',
        // });

        if (mounted) {

          _showSnackBar(
            "Registrasi berhasil.",
            isError: false,
          );

          Navigator.pop(context);
        }
      }

    } on AuthException catch (e) {

      debugPrint(
        "AUTH ERROR: ${e.message}",
      );

      _showSnackBar(
        e.message,
        isError: true,
      );

    } catch (e) {

      debugPrint(
        "REGISTER ERROR: $e",
      );

      _showSnackBar(
        e.toString(),
        isError: true,
      );
    }

    finally {

      if (mounted) {

        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(
    String message, {
    bool isError = true,
  }) {

    ScaffoldMessenger.of(context)
        .showSnackBar(

      SnackBar(

        content: Text(message),

        backgroundColor:
            isError
                ? Colors.red
                : Colors.green,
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
            height: size.height * 0.26,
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
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: -50,
            child: Container(
              width: 100,
              height: 100,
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
                  // ── Tombol kembali + brand ──
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.35),
                                width: 1),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.35),
                              width: 1),
                        ),
                        child: const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Finance Manager',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Buat Akun Baru ✨',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Lengkapi data di bawah untuk mulai mengelola keuangan.',
                    style: TextStyle(
                        fontSize: 14.5, color: Colors.white.withOpacity(0.85)),
                  ),
                  const SizedBox(height: 22),

                  // ── Kartu form melayang ──
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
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
                          label: 'Nama Lengkap',
                          hint: 'Masukkan nama lengkap',
                          controller: _nameController,
                          icon: Icons.person_outline_rounded,
                        ),
                        const SizedBox(height: 18),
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
                          hint: 'Buat kata sandi',
                          isPassword: true,
                          controller: _passwordController,
                          icon: Icons.lock_outline_rounded,
                          obscureValue: _obscurePassword,
                          onToggleObscure: () => setState(
                                  () => _obscurePassword = !_obscurePassword),
                        ),
                        const SizedBox(height: 18),
                        _buildTextField(
                          label: 'Konfirmasi Password',
                          hint: 'Ulangi kata sandi',
                          isPassword: true,
                          controller: _confirmPasswordController,
                          icon: Icons.lock_outline_rounded,
                          obscureValue: _obscureConfirmPassword,
                          onToggleObscure: () => setState(() =>
                          _obscureConfirmPassword =
                          !_obscureConfirmPassword),
                        ),
                        const SizedBox(height: 26),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleSignUp,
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
                              'Daftar Sekarang',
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

                  const SizedBox(height: 26),
                  Center(
                    child: RichText(
                      text: TextSpan(
                        text: 'Sudah punya akun? ',
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 14.5),
                        children: [
                          WidgetSpan(
                            alignment: PlaceholderAlignment.middle,
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const Text(
                                'Masuk di sini',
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
    bool obscureValue = false,
    VoidCallback? onToggleObscure,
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
          obscureText: isPassword ? obscureValue : false,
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
                obscureValue
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.grey.shade500,
                size: 20,
              ),
              onPressed: onToggleObscure,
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