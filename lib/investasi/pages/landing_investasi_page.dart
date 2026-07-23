import 'package:flutter/material.dart';
import 'assessment_risiko_page.dart';

/// Halaman landing investasi — ditampilkan saat user BELUM punya profil risiko.
/// Sesuai mockup "2. Halaman Investasi (Landing)".
class LandingInvestasiPage extends StatelessWidget {
  const LandingInvestasiPage({super.key});

  static const Color mainColor = Color(0xFF0A6847);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text('Investasi',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Belajar investasi sesuai\nprofil risiko Anda',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                height: 1.3,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Dapatkan pengalaman belajar yang personal, praktis, dan aman.',
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),

            // Ilustrasi sederhana pengganti gambar custom
            Container(
              height: 170,
              width: double.infinity,
              decoration: BoxDecoration(
                color: mainColor.withOpacity(0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Icon(Icons.savings_rounded,
                    size: 72, color: mainColor),
              ),
            ),

            const SizedBox(height: 28),

            // --- CARD PROFIL BELUM DITENTUKAN ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9FA),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: mainColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.shield_outlined,
                            color: mainColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Profil Risiko',
                              style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'Belum Ditentukan',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Yuk, kenali profil risiko Anda terlebih dahulu.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AssessmentRisikoPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: mainColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Mulai Assessment',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Apa yang akan Anda dapatkan?',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ..._benefitList.map((b) => _buildBenefitItem(b)),
          ],
        ),
      ),
    );
  }

  static const List<String> _benefitList = [
    'Profil Risiko Personal',
    'Modul Edukasi Interaktif',
    'Simulasi Skenario Investasi',
    'Feedback Kesesuaian',
    'Achievement Menarik',
  ];

  Widget _buildBenefitItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: mainColor, size: 18),
          const SizedBox(width: 10),
          Text(text, style: const TextStyle(fontSize: 13.5)),
        ],
      ),
    );
  }
}
