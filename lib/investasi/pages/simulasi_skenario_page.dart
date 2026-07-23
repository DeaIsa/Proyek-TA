import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:finance_manager_ta/investasi/models/risk_profile_theme.dart';

/// Simulasi Investasi — kalkulator potensi pertumbuhan investasi.
/// Input: modal awal & lama investasi (tahun).
/// Hasil dihitung berdasarkan estimasi return tahunan sesuai profil risiko
/// (disamakan dengan angka di HasilSimulasiPage):
///   - Konservatif : 5% / tahun  (BI-Rate/LPS ±4-6%, RD Pasar Uang ±4.5-5.5%)
///   - Moderat     : 10% / tahun (SBN/ORI/Sukuk kupon ±6-7%,
///                                RD Pendapatan Tetap ±8-10%)
///   - Agresif     : 15% / tahun (batas atas CAGR historis IHSG ±10-13%,
///                                saham blue chip sering ±12-15%)
class SimulasiSkenarioPage extends StatefulWidget {
  final String riskProfile;

  const SimulasiSkenarioPage({super.key, required this.riskProfile});

  @override
  State<SimulasiSkenarioPage> createState() => _SimulasiSkenarioPageState();
}

class _SimulasiSkenarioPageState extends State<SimulasiSkenarioPage> {
  final TextEditingController _modalController = TextEditingController();
  final TextEditingController _lamaController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final _currencyFormat =
  NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);

  double? _modalAwal;
  int? _lamaTahun;
  bool _sudahHitung = false;

  @override
  void dispose() {
    _modalController.dispose();
    _lamaController.dispose();
    super.dispose();
  }

  /// Estimasi return tahunan (point estimate) berdasarkan profil risiko.
  /// Disamakan dengan angka yang dipakai di HasilSimulasiPage.
  double _returnRate(String profil) {
    switch (profil.toLowerCase()) {
      case 'konservatif':
        return 0.05;
      case 'agresif':
        return 0.15;
      case 'moderat':
      default:
        return 0.10;
    }
  }

  /// Pertumbuhan majemuk (compound) sederhana: modal * (1 + r) ^ tahun
  double _hitungPertumbuhan(double modal, double rateTahunan, int tahun) {
    return modal * _pow(1 + rateTahunan, tahun);
  }

  double _pow(double base, int exponent) {
    double result = 1.0;
    for (int i = 0; i < exponent; i++) {
      result *= base;
    }
    return result;
  }

  /// Format singkat buat label sumbu Y grafik (biar gak wrap 2 baris).
  /// Contoh: 1932612 -> "1,9jt", 500000 -> "500rb", 0 -> "0"
  String _formatSumbu(double value) {
    if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(1).replaceAll('.', ',')}M';
    } else if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1).replaceAll('.', ',')}jt';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}rb';
    }
    return value.toStringAsFixed(0);
  }

  void _hitungSimulasi() {
    if (!_formKey.currentState!.validate()) return;

    final modal = double.parse(
        _modalController.text.replaceAll('.', '').replaceAll(',', ''));
    final tahun = int.parse(_lamaController.text);

    setState(() {
      _modalAwal = modal;
      _lamaTahun = tahun;
      _sudahHitung = true;
    });

    final rate = _returnRate(widget.riskProfile);
    final hasilAkhir = _hitungPertumbuhan(modal, rate, tahun);
    _simpanRiwayatSimulasi(
      modal: modal,
      tahun: tahun,
      ratePersen: rate * 100,
      hasilAkhir: hasilAkhir,
    );
  }

  /// Simpan riwayat simulasi ke tabel investment_simulations.
  /// Tidak memblokir UI -- kalau gagal, hasil tetap tampil di layar,
  /// cuma nggak tersimpan sebagai riwayat.
  Future<void> _simpanRiwayatSimulasi({
    required double modal,
    required int tahun,
    required double ratePersen,
    required double hasilAkhir,
  }) async {
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      await supabase.from('investment_simulations').insert({
        'user_id': user.id,
        'risk_profile': widget.riskProfile.toLowerCase(),
        'initial_amount': modal,
        'duration_months': tahun * 12,
        'expected_return_percent': ratePersen,
        'estimated_final_value': hasilAkhir,
      });
    } catch (e) {
      debugPrint('Error menyimpan riwayat investment_simulations: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = RiskProfileTheme.fromLabel(widget.riskProfile);
    final rate = _returnRate(widget.riskProfile);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text('Simulasi Investasi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- BADGE PROFIL RISIKO ---
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: theme.lightBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shield_rounded,
                          color: theme.mainColor, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Profil Risiko: ${theme.label}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: theme.mainColor,
                              ),
                            ),
                            Text(
                              'Estimasi return ${(rate * 100).toStringAsFixed(0)}% per tahun',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Hitung Potensi Pertumbuhan',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Masukkan modal awal dan lama investasi untuk melihat estimasi hasilnya.',
                  style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 20),

                // --- INPUT MODAL AWAL ---
                const Text('Modal Awal',
                    style:
                    TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _modalController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [_RibuanInputFormatter()],
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    hintText: 'Contoh: 1.000.000',
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: theme.mainColor, width: 1.6),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Modal awal wajib diisi';
                    }
                    final parsed =
                    double.tryParse(value.replaceAll('.', '').replaceAll(',', ''));
                    if (parsed == null || parsed <= 0) {
                      return 'Masukkan angka yang valid';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 18),

                // --- INPUT LAMA INVESTASI ---
                const Text('Lama Investasi (tahun)',
                    style:
                    TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _lamaController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    suffixText: 'tahun',
                    hintText: 'Contoh: 5',
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: theme.mainColor, width: 1.6),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Lama investasi wajib diisi';
                    }
                    final parsed = int.tryParse(value);
                    if (parsed == null || parsed <= 0 || parsed > 50) {
                      return 'Masukkan antara 1 - 50 tahun';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _hitungSimulasi,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.mainColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Hitung Simulasi',
                      style: TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),

                // --- HASIL SIMULASI ---
                if (_sudahHitung && _modalAwal != null && _lamaTahun != null)
                  _buildHasilSimulasi(theme, rate),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHasilSimulasi(RiskProfileTheme theme, double rate) {
    final modal = _modalAwal!;
    final tahun = _lamaTahun!;

    final hasil = _hitungPertumbuhan(modal, rate, tahun);
    final untung = hasil - modal;

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Estimasi Hasil Investasi',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Setelah $tahun tahun, dengan profil ${theme.label.toLowerCase()}:',
            style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 14),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.lightBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.mainColor.withOpacity(0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perkiraan Nilai Akhir',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 6),
                Text(
                  _currencyFormat.format(hasil),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.mainColor,
                  ),
                ),
                const SizedBox(height: 14),
                Divider(color: theme.mainColor.withOpacity(0.15)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _hasilItem(
                        label: 'Modal Awal',
                        value: _currencyFormat.format(modal),
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Expanded(
                      child: _hasilItem(
                        label: 'Estimasi Keuntungan',
                        value: _currencyFormat.format(untung),
                        color: theme.mainColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // --- GRAFIK PROYEKSI PERTUMBUHAN ---
          _buildGrafikProyeksi(theme, modal, rate, tahun),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 16, color: Colors.amber.shade800),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Simulasi ini hanya estimasi berdasarkan rata-rata historis dan tidak menjamin hasil investasi di masa depan. Selalu lakukan riset sebelum berinvestasi.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hasilItem(
      {required String label, required String value, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // GRAFIK PROYEKSI PERTUMBUHAN (pakai modal & tahun beneran dari user)
  // ═══════════════════════════════════════════════════════════
  Widget _buildGrafikProyeksi(
      RiskProfileTheme theme, double modal, double rate, int tahun) {
    // Tentukan titik-titik tahun yang ditampilkan di grafik.
    // Kalau tahunnya pendek (<=10), tampilkan tiap tahun.
    // Kalau panjang, tampilkan ~6 titik yang tersebar rata biar gak padat.
    final List<int> titikTahun;
    if (tahun <= 10) {
      titikTahun = List.generate(tahun + 1, (i) => i);
    } else {
      const jumlahTitik = 6;
      titikTahun = List.generate(
        jumlahTitik,
            (i) => (tahun * i / (jumlahTitik - 1)).round(),
      );
    }

    final spots = <FlSpot>[
      for (final t in titikTahun)
        FlSpot(t.toDouble(), _hitungPertumbuhan(modal, rate, t)),
    ];
    final maxY = spots.last.y * 1.2;
    const Color garisBiru = Color(0xFF5DADE2);
    // Interval label sumbu-X: kalau rentangnya pendek (<=6 tahun),
    // tampilkan SEMUA tahun (interval 1) biar gak ada yang kelewat
    // kayak "Th 1"/"Th 3" hilang. Kalau panjang, baru dirapetin.
    final double bottomInterval;
    if (tahun <= 6) {
      bottomInterval = 1;
    } else {
      bottomInterval = (tahun / 5).ceil().toDouble();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Grafik Proyeksi Pertumbuhan',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(4, 16, 16, 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: Colors.grey.shade300,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: maxY / 4,
                      getTitlesWidget: (value, meta) => Text(
                        _formatSumbu(value),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: bottomInterval,
                      getTitlesWidget: (value, meta) {
                        final isTerakhir = value.toInt() == tahun;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Th ${value.toInt()}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                              isTerakhir ? FontWeight.w800 : FontWeight.w500,
                              color: isTerakhir
                                  ? garisBiru
                                  : Colors.grey.shade500,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  getTouchedSpotIndicator: (barData, indicators) {
                    return indicators.map((i) {
                      return TouchedSpotIndicatorData(
                        FlLine(
                          color: garisBiru.withOpacity(0.35),
                          strokeWidth: 1.5,
                          dashArray: [4, 4],
                        ),
                        FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, bar, index) =>
                              FlDotCirclePainter(
                                radius: 5,
                                color: Colors.white,
                                strokeWidth: 2.5,
                                strokeColor: garisBiru,
                              ),
                        ),
                      );
                    }).toList();
                  },
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: Colors.white,
                    tooltipRoundedRadius: 12,
                    tooltipBorder: BorderSide(
                        color: garisBiru.withOpacity(0.4), width: 1),
                    tooltipPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((s) {
                        return LineTooltipItem(
                          'Tahun ke-${s.x.toInt()}\n',
                          TextStyle(
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w600,
                            fontSize: 10.5,
                          ),
                          children: [
                            TextSpan(
                              text: _currencyFormat.format(s.y),
                              style: const TextStyle(
                                color: Color(0xFF0F172A),
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: garisBiru,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          garisBiru.withOpacity(0.18),
                          garisBiru.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Ketuk grafik untuk lihat nilai di tahun tertentu.',
          style: TextStyle(fontSize: 10.5, color: Colors.grey.shade400),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
// FORMATTER: otomatis tambah titik pemisah ribuan saat mengetik
// Contoh: ketik "1000000" -> tampil "1.000.000"
// ═══════════════════════════════════════════════════════════
class _RibuanInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    // Ambil digit polos aja, buang semua titik/koma/karakter lain.
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.isEmpty) {
      return const TextEditingValue(text: '');
    }

    // Format ulang dengan titik tiap 3 digit dari belakang.
    final buffer = StringBuffer();
    for (int i = 0; i < digitsOnly.length; i++) {
      final posDariBelakang = digitsOnly.length - i;
      buffer.write(digitsOnly[i]);
      if (posDariBelakang > 1 && posDariBelakang % 3 == 1) {
        buffer.write('.');
      }
    }
    final formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}