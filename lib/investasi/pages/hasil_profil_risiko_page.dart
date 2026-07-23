import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:finance_manager_ta/investasi/models/risk_profile_theme.dart';
import 'package:finance_manager_ta/investasi/pages/investasi_dashboard_page.dart';

/// Hasil Profil Risiko — tampil setelah assessment selesai.
/// Sesuai mockup "4. Hasil Profil Risiko".
///
class HasilProfilRisikoPage extends StatefulWidget {
  final String riskProfile;
  final int skor; // skor dalam persen (0-100), dipakai untuk tampilan
  final int totalSkor; // skor mentah, disimpan ke user_assessments

  const HasilProfilRisikoPage({
    super.key,
    required this.riskProfile,
    required this.skor,
    required this.totalSkor,
  });

  @override
  State<HasilProfilRisikoPage> createState() => _HasilProfilRisikoPageState();
}

class _HasilProfilRisikoPageState extends State<HasilProfilRisikoPage> {
  bool _isLoading = false;

  Future<void> _lanjutKeDashboard() async {
    setState(() => _isLoading = true);
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user != null) {
        final existingMetadata = user.userMetadata ?? {};
        final updatedMetadata = Map<String, dynamic>.from(existingMetadata);
        updatedMetadata['risk_profile'] = widget.riskProfile;
        updatedMetadata['risk_score'] = widget.skor;
        if (updatedMetadata['virtual_cash'] == null) {
          updatedMetadata['virtual_cash'] = 10000000;
          updatedMetadata['virtual_xp'] = 0;
          updatedMetadata['virtual_badges'] = <String>[];
          updatedMetadata['completed_modules'] = <String>[];
        }

        await supabase.auth.updateUser(UserAttributes(data: updatedMetadata));

        try {
          await supabase
              .from('profiles')
              .update({'risk_profile': widget.riskProfile})
              .eq('id', user.id);
        } catch (e) {
          debugPrint('Ignore profiles risk_profile update error: $e');
        }

        // Simpan ringkasan hasil ke riwayat user_assessments.
        // Tidak insert ke user_assessment_answers karena pertanyaan masih
        // hardcode di kode (bukan baris asli di assessment_questions/options),
        // jadi tidak ada question_id/option_id valid untuk disimpan per-jawaban.
        try {
          await supabase.from('user_assessments').insert({
            'user_id': user.id,
            'total_score': widget.totalSkor,
            'risk_profile': widget.riskProfile.toLowerCase(),
          });
        } catch (e) {
          debugPrint('Error menyimpan riwayat user_assessments: $e');
        }
      }
    } catch (e) {
      debugPrint('Error menyimpan profil risiko: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) =>
                InvestasiDashboardPage(riskProfile: widget.riskProfile),
          ),
              (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = RiskProfileTheme.fromLabel(widget.riskProfile);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text('Hasil Profil Risiko',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- CARD SKOR & PROFIL ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.lightBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Profil Risiko Anda',
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.grey.shade700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  theme.label,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: theme.mainColor,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Skor Anda',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade600),
                                ),
                                Text(
                                  '${widget.skor} / 100',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: SizedBox(
                                    width: 130,
                                    child: LinearProgressIndicator(
                                      value: widget.skor / 100,
                                      minHeight: 6,
                                      backgroundColor: Colors.white,
                                      valueColor: AlwaysStoppedAnimation<
                                          Color>(theme.mainColor),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: theme.mainColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.star_rounded,
                                color: Colors.amber, size: 26),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // --- KARAKTERISTIK ---
                    const Text(
                      'Karakteristik Anda',
                      style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    ...theme.karakteristik.map(
                          (k) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_rounded,
                                color: theme.mainColor, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(k,
                                  style: const TextStyle(fontSize: 13.5)),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- REKOMENDASI UMUM ---
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rekomendasi Umum',
                            style: TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            theme.rekomendasiUmum,
                            style: TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                'Lihat Selengkapnya',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: theme.mainColor,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(Icons.arrow_forward_ios_rounded,
                                  size: 10, color: theme.mainColor),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- BUTTON LANJUT ---
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _lanjutKeDashboard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.mainColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5),
                  )
                      : const Text(
                    'Lanjut ke Dashboard Investasi',
                    style: TextStyle(
                        fontSize: 14.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}