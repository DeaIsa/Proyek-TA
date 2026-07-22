import 'package:flutter/material.dart';
import '../models/badge_achievement.dart';

const Color _mainColor = Color(0xFF0A6847);

/// Achievement / Badge — sesuai mockup "10. Achievement".
/// Data statis dulu; ganti ke Supabase setelah tabel progress siap.
class AchievementPage extends StatelessWidget {
  final bool assessmentDone;
  final bool moduleStarted;
  final bool simulationDone;

  const AchievementPage({
    super.key,
    this.assessmentDone = true,
    this.moduleStarted = true,
    this.simulationDone = true,
  });

  @override
  Widget build(BuildContext context) {
    final badgeList = BadgeAchievement.daftarBadge(
      assessmentDone: assessmentDone,
      moduleStarted: moduleStarted,
      simulationDone: simulationDone,
    );
    final totalUnlocked = badgeList.where((b) => b.unlocked).length;

    final unlockedBadges = badgeList.where((b) => b.unlocked).toList();
    final lockedBadges = badgeList.where((b) => !b.unlocked).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text('Achievement',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- CARD TOTAL BADGE ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Badge',
                        style: TextStyle(
                            fontSize: 12.5, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$totalUnlocked / ${badgeList.length}',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.emoji_events_rounded,
                      color: Colors.amber, size: 32),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          if (unlockedBadges.isNotEmpty) ...[
            const Text(
              'Badge yang Didapat',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ...unlockedBadges.map((b) => _buildBadgeTile(b)),
            const SizedBox(height: 16),
          ],

          if (lockedBadges.isNotEmpty) ...[
            const Text(
              'Badge Terkunci',
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Row(
              children: lockedBadges.take(3).map((b) {
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.lock_outline_rounded,
                            color: Colors.grey.shade400, size: 22),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 20),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                foregroundColor: _mainColor,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Lihat Semua Badge',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward_ios_rounded, size: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeTile(BadgeAchievement badge) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: badge.color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(badge.icon, color: badge.color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(badge.judul,
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  badge.deskripsi,
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
