import 'package:flutter/material.dart';

// =============================================
// RISK PROFILE THEME
// Menyatukan styling (warna, label, dst) untuk tiap profil risiko
// agar konsisten dipakai di semua halaman investasi.
// =============================================
enum RiskProfileType { konservatif, moderat, agresif }

class RiskProfileTheme {
  final RiskProfileType type;
  final String label;
  final String shortDesc;
  final Color mainColor;
  final Color lightBg;
  final IconData icon;
  final List<String> karakteristik;
  final String rekomendasiUmum;

  const RiskProfileTheme({
    required this.type,
    required this.label,
    required this.shortDesc,
    required this.mainColor,
    required this.lightBg,
    required this.icon,
    required this.karakteristik,
    required this.rekomendasiUmum,
  });

  static RiskProfileTheme fromLabel(String label) {
    switch (label) {
      case 'Konservatif':
        return const RiskProfileTheme(
          type: RiskProfileType.konservatif,
          label: 'KONSERVATIF',
          shortDesc: 'Keamanan Utama',
          mainColor: Color(0xFF0A6847),
          lightBg: Color(0xFFEFF9EF),
          icon: Icons.security_rounded,
          karakteristik: [
            'Risiko rendah',
            'Stabilitas modal jadi prioritas',
            'Cocok untuk tujuan jangka pendek-menengah',
          ],
          rekomendasiUmum:
              'Anda cenderung mengutamakan keamanan dana dibanding potensi keuntungan besar.',
        );
      case 'Agresif':
        return const RiskProfileTheme(
          type: RiskProfileType.agresif,
          label: 'AGRESIF',
          shortDesc: 'Imbal Hasil Maksimal',
          mainColor: Color(0xFFC0392B),
          lightBg: Color(0xFFFDEDEB),
          icon: Icons.rocket_launch_rounded,
          karakteristik: [
            'Risiko tinggi',
            'Potensi return maksimal',
            'Cocok untuk pertumbuhan jangka panjang',
          ],
          rekomendasiUmum:
              'Anda cenderung berani mengambil risiko lebih besar demi potensi keuntungan yang maksimal.',
        );
      case 'Moderat':
      default:
        return const RiskProfileTheme(
          type: RiskProfileType.moderat,
          label: 'MODERAT',
          shortDesc: 'Pertumbuhan Stabil',
          mainColor: Color(0xFF0A6847),
          lightBg: Color(0xFFEFF9EF),
          icon: Icons.balance_rounded,
          karakteristik: [
            'Risiko menengah',
            'Potensi return menengah',
            'Cocok untuk pertumbuhan jangka menengah',
          ],
          rekomendasiUmum:
              'Anda cenderung seimbang dalam mengambil risiko dan peluang.',
        );
    }
  }
}
