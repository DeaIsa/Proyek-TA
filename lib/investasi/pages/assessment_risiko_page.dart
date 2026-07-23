import 'package:flutter/material.dart';
import 'hasil_profil_risiko_page.dart';

class _PertanyaanAssessment {
  final String title;
  final List<_OpsiAssessment> opsi;

  const _PertanyaanAssessment({required this.title, required this.opsi});
}

class _OpsiAssessment {
  final String label;
  final IconData icon;
  final int skor;

  const _OpsiAssessment(
      {required this.label, required this.icon, required this.skor});
}

/// Assessment Risiko — step-by-step, 1 pertanyaan per halaman.
/// 10 pertanyaan untuk menentukan profil risiko: Konservatif, Moderat, Agresif.
class AssessmentRisikoPage extends StatefulWidget {
  const AssessmentRisikoPage({super.key});

  @override
  State<AssessmentRisikoPage> createState() => _AssessmentRisikoPageState();
}

class _AssessmentRisikoPageState extends State<AssessmentRisikoPage> {
  static const Color mainColor = Color(0xFF0A6847);

  int _currentIndex = 0;
  int? _selectedOpsi;
  final List<int> _scores = [];

  static final List<_PertanyaanAssessment> _pertanyaanList = [
    _PertanyaanAssessment(
      title: 'Berapa dana awal yang ingin Anda investasikan?',
      opsi: [
        _OpsiAssessment(
            label: '< Rp1.000.000',
            icon: Icons.savings_outlined,
            skor: 1),
        _OpsiAssessment(
            label: 'Rp1jt – Rp10jt',
            icon: Icons.account_balance_wallet_outlined,
            skor: 3),
        _OpsiAssessment(
            label: '> Rp10.000.000', icon: Icons.payments_outlined, skor: 5),
      ],
    ),
    _PertanyaanAssessment(
      title: 'Bagaimana kondisi penghasilan Anda?',
      opsi: [
        _OpsiAssessment(
            label: 'Tidak tetap', icon: Icons.help_outline_rounded, skor: 1),
        _OpsiAssessment(
            label: 'Cukup stabil', icon: Icons.trending_flat_rounded, skor: 3),
        _OpsiAssessment(
            label: 'Sangat stabil & rutin',
            icon: Icons.verified_outlined,
            skor: 5),
      ],
    ),
    _PertanyaanAssessment(
      title: 'Berapa lama Anda berencana untuk berinvestasi?',
      opsi: [
        _OpsiAssessment(
            label: '< 1 tahun', icon: Icons.schedule_rounded, skor: 1),
        _OpsiAssessment(
            label: '1 – 5 tahun', icon: Icons.calendar_month_rounded, skor: 3),
        _OpsiAssessment(
            label: '> 5 tahun', icon: Icons.hourglass_bottom_rounded, skor: 5),
      ],
    ),
    _PertanyaanAssessment(
      title: 'Apa tujuan utama Anda berinvestasi?',
      opsi: [
        _OpsiAssessment(
            label: 'Menjaga nilai uang', icon: Icons.shield_outlined, skor: 1),
        _OpsiAssessment(
            label: 'Pertumbuhan bertahap',
            icon: Icons.trending_up_rounded,
            skor: 3),
        _OpsiAssessment(
            label: 'Pertumbuhan maksimal',
            icon: Icons.rocket_launch_outlined,
            skor: 5),
      ],
    ),
    _PertanyaanAssessment(
      title: 'Jika nilai investasi turun 15%, apa reaksi Anda?',
      opsi: [
        _OpsiAssessment(
            label: 'Tarik semua dana',
            icon: Icons.cancel_outlined,
            skor: 1),
        _OpsiAssessment(
            label: 'Pantau dulu', icon: Icons.visibility_outlined, skor: 3),
        _OpsiAssessment(
            label: 'Tetap tenang', icon: Icons.self_improvement_rounded, skor: 5),
      ],
    ),
    _PertanyaanAssessment(
      title: 'Seberapa penting dana ini bisa dicairkan kapan saja?',
      opsi: [
        _OpsiAssessment(
            label: 'Sangat penting', icon: Icons.bolt_rounded, skor: 1),
        _OpsiAssessment(
            label: 'Cukup penting', icon: Icons.timelapse_rounded, skor: 3),
        _OpsiAssessment(
            label: 'Tidak terlalu penting',
            icon: Icons.lock_clock_outlined,
            skor: 5),
      ],
    ),
    _PertanyaanAssessment(
      title: 'Jika belum untung selama 2 tahun, Anda akan?',
      opsi: [
        _OpsiAssessment(
            label: 'Berhenti', icon: Icons.stop_circle_outlined, skor: 1),
        _OpsiAssessment(
            label: 'Evaluasi strategi', icon: Icons.search_rounded, skor: 3),
        _OpsiAssessment(
            label: 'Lanjut terus', icon: Icons.repeat_rounded, skor: 5),
      ],
    ),
    _PertanyaanAssessment(
      title: 'Sikap terhadap investasi High Risk High Return?',
      opsi: [
        _OpsiAssessment(
            label: 'Menghindari', icon: Icons.block_rounded, skor: 1),
        _OpsiAssessment(
            label: 'Coba sedikit', icon: Icons.adjust_rounded, skor: 3),
        _OpsiAssessment(
            label: 'Sangat tertarik',
            icon: Icons.local_fire_department_outlined,
            skor: 5),
      ],
    ),
    _PertanyaanAssessment(
      title: 'Seberapa sering Anda memantau investasi?',
      opsi: [
        _OpsiAssessment(
            label: 'Setiap saat (panikan)',
            icon: Icons.notifications_active_outlined,
            skor: 1),
        _OpsiAssessment(
            label: 'Sesekali saja',
            icon: Icons.remove_red_eye_outlined,
            skor: 3),
        _OpsiAssessment(
            label: 'Jarang (fokus jangka panjang)',
            icon: Icons.self_improvement_outlined,
            skor: 5),
      ],
    ),
    _PertanyaanAssessment(
      title: 'Pernyataan mana yang menggambarkan Anda?',
      opsi: [
        _OpsiAssessment(
            label: 'Takut Rugi', icon: Icons.health_and_safety_outlined, skor: 1),
        _OpsiAssessment(
            label: 'Seimbang', icon: Icons.balance_rounded, skor: 3),
        _OpsiAssessment(
            label: 'Berani Rugi demi Untung',
            icon: Icons.whatshot_outlined,
            skor: 5),
      ],
    ),
  ];

  void _pilihOpsi(int skor) {
    setState(() => _selectedOpsi = skor);
  }

  void _lanjut() {
    if (_selectedOpsi == null) return;

    _scores.add(_selectedOpsi!);

    if (_currentIndex < _pertanyaanList.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOpsi = null;
      });
    } else {
      final totalSkor = _scores.reduce((a, b) => a + b);
      final maxSkor = _pertanyaanList.length * 5;
      final skorPersen = ((totalSkor / maxSkor) * 100).round();

      String profil;
      if (skorPersen <= 40) {
        profil = 'Konservatif';
      } else if (skorPersen <= 70) {
        profil = 'Moderat';
      } else {
        profil = 'Agresif';
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HasilProfilRisikoPage(
            riskProfile: profil,
            skor: skorPersen,
            totalSkor: totalSkor,
          ),
        ),
      );
    }
  }

  void _kembali() {
    if (_currentIndex == 0) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _currentIndex--;
      _selectedOpsi = _scores.isNotEmpty ? _scores.removeLast() : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pertanyaan = _pertanyaanList[_currentIndex];
    final totalStep = _pertanyaanList.length;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _kembali,
        ),
        title: const Text('Assessment Risiko',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- PROGRESS BAR + STEP COUNTER ---
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (_currentIndex + 1) / totalStep,
                        minHeight: 6,
                        backgroundColor: Colors.grey.shade200,
                        valueColor:
                        const AlwaysStoppedAnimation<Color>(mainColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${_currentIndex + 1} dari $totalStep',
                    style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // --- PERTANYAAN ---
              Text(
                pertanyaan.title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 24),

              // --- OPSI JAWABAN ---
              Expanded(
                child: ListView.separated(
                  itemCount: pertanyaan.opsi.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final opsi = pertanyaan.opsi[i];
                    final isSelected = _selectedOpsi == opsi.skor;
                    return GestureDetector(
                      onTap: () => _pilihOpsi(opsi.skor),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? mainColor.withOpacity(0.06)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? mainColor
                                : Colors.grey.shade300,
                            width: isSelected ? 1.6 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? mainColor.withOpacity(0.12)
                                    : Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                opsi.icon,
                                size: 18,
                                color: isSelected
                                    ? mainColor
                                    : Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                opsi.label,
                                style: TextStyle(
                                  fontSize: 13.8,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? const Color(0xFF1E293B)
                                      : Colors.black87,
                                  height: 1.3,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check_circle_rounded,
                                  color: mainColor, size: 22),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // --- BUTTON LANJUT ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedOpsi == null ? null : _lanjut,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
                    disabledBackgroundColor: Colors.grey.shade300,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    _currentIndex == totalStep - 1
                        ? 'Lihat Hasil'
                        : 'Selanjutnya',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
