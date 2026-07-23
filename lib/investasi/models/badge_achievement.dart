import 'package:flutter/material.dart';

// =============================================
// BADGE / ACHIEVEMENT (statis dulu)
// =============================================
class BadgeAchievement {
  final String id;
  final String judul;
  final String deskripsi;
  final IconData icon;
  final Color color;
  final bool unlocked;

  const BadgeAchievement({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.icon,
    required this.color,
    this.unlocked = false,
  });

  static List<BadgeAchievement> daftarBadge({
    bool assessmentDone = false,
    bool moduleStarted = false,
    bool simulationDone = false,
  }) {
    return [
      BadgeAchievement(
        id: 'assessment_selesai',
        judul: 'Assessment Selesai',
        deskripsi: 'Menyelesaikan assessment profil risiko',
        icon: Icons.fact_check_rounded,
        color: const Color(0xFF0A6847),
        unlocked: assessmentDone,
      ),
      BadgeAchievement(
        id: 'modul_pertama',
        judul: 'Modul Pertama',
        deskripsi: 'Menyelesaikan 1 modul edukasi',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF2980B9),
        unlocked: moduleStarted,
      ),
      BadgeAchievement(
        id: 'simulasi_pertama',
        judul: 'Simulasi Pertama',
        deskripsi: 'Menyelesaikan simulasi skenario pertama',
        icon: Icons.stars_rounded,
        color: const Color(0xFFE67E22),
        unlocked: simulationDone,
      ),
      const BadgeAchievement(
        id: 'investor_konsisten',
        judul: 'Investor Konsisten',
        deskripsi: 'Login dan belajar 7 hari berturut-turut',
        icon: Icons.lock_outline_rounded,
        color: Color(0xFF7F8C8D),
      ),
      const BadgeAchievement(
        id: 'master_diversifikasi',
        judul: 'Master Diversifikasi',
        deskripsi: 'Menyelesaikan semua modul edukasi',
        icon: Icons.lock_outline_rounded,
        color: Color(0xFF7F8C8D),
      ),
      const BadgeAchievement(
        id: 'simulator_ahli',
        judul: 'Simulator Ahli',
        deskripsi: 'Menyelesaikan 5 skenario simulasi',
        icon: Icons.lock_outline_rounded,
        color: Color(0xFF7F8C8D),
      ),
    ];
  }
}
