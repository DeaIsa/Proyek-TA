import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/risk_profile_theme.dart';
import 'simulasi_skenario_page.dart';

const Color _mainColor = Color(0xFF0A6847);

/// Hasil Simulasi & Feedback — sesuai mockup "9. Hasil Simulasi & Feedback".
class HasilSimulasiPage extends StatelessWidget {
  final String riskProfile;
  final int persentaseKesesuaian;

  const HasilSimulasiPage({
    super.key,
    required this.riskProfile,
    required this.persentaseKesesuaian,
  });

  String get _emoji {
    if (persentaseKesesuaian >= 75) return '😊';
    if (persentaseKesesuaian >= 50) return '🙂';
    return '🤔';
  }

  String get _labelKesesuaian {
    if (persentaseKesesuaian >= 75) return 'Sesuai';
    if (persentaseKesesuaian >= 50) return 'Cukup Sesuai';
    return 'Kurang Sesuai';
  }

  List<String> get _ringkasan {
    if (persentaseKesesuaian >= 75) {
      return [
        'Anda cukup seimbang dalam memilih risiko.',
        'Perhatikan alokasi pada instrumen berisiko tinggi.',
        'Pertahankan strategi diversifikasi.',
      ];
    } else if (persentaseKesesuaian >= 50) {
      return [
        'Sebagian keputusan Anda sesuai dengan profil risiko.',
        'Ada beberapa pilihan yang kurang sesuai dengan profil Anda.',
        'Coba pertimbangkan lagi toleransi risiko Anda.',
      ];
    }
    return [
      'Banyak keputusan Anda berbeda dari profil risiko Anda.',
      'Pertimbangkan kembali toleransi risiko sebelum berinvestasi.',
      'Pelajari lagi modul edukasi terkait manajemen risiko.',
    ];
  }

  /// Estimasi return tahunan (point estimate) berdasarkan profil risiko.
  /// - Konservatif 5% : BI-Rate/LPS ±4-6%, Reksa Dana Pasar Uang ±4.5-5.5%.
  /// - Moderat 10%    : SBN/ORI/Sukuk Ritel kupon ±6-7%, Reksa Dana
  ///                    Pendapatan Tetap ±8-10%.
  /// - Agresif 15%    : batas atas CAGR historis IHSG ±10-13%, saham blue
  ///                    chip (mis. BBCA/BBRI) sering ±12-15%/tahun.
  double get _returnRate {
    switch (riskProfile.toLowerCase()) {
      case 'konservatif':
        return 0.05;
      case 'agresif':
        return 0.15;
      case 'moderat':
      default:
        return 0.10;
    }
  }

  /// Modal ilustrasi yang dipakai buat proyeksi (bukan input user).
  static const double _modalIlustrasi = 10000000;

  double _proyeksi(int tahun) {
    double total = _modalIlustrasi;
    for (int i = 0; i < tahun; i++) {
      total *= (1 + _returnRate);
    }
    return total;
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

  @override
  Widget build(BuildContext context) {
    final theme = RiskProfileTheme.fromLabel(riskProfile);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FA),
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text('Hasil Simulasi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- HERO CARD: KESESUAIAN PROFIL RISIKO ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.mainColor,
                      theme.mainColor.withOpacity(0.82),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: theme.mainColor.withOpacity(0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'KESESUAIAN DENGAN PROFIL RISIKO',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Colors.white.withOpacity(0.75),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // --- Gauge lingkaran ---
                    SizedBox(
                      width: 148,
                      height: 148,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 148,
                            height: 148,
                            child: CircularProgressIndicator(
                              value: persentaseKesesuaian / 100,
                              strokeWidth: 11,
                              backgroundColor: Colors.white.withOpacity(0.18),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                  Colors.white),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$persentaseKesesuaian%',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(_emoji,
                                  style: const TextStyle(fontSize: 20)),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _labelKesesuaian,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Ringkasan Hasil',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Sebagian besar keputusan Anda sudah sesuai dengan profil $riskProfile.',
                style: TextStyle(
                    fontSize: 13, height: 1.5, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 14),
              ..._ringkasan.map(
                    (r) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: theme.lightBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.check_rounded,
                            color: theme.mainColor, size: 15),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(r,
                              style: const TextStyle(
                                  fontSize: 13, height: 1.4)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // --- PROYEKSI PERTUMBUHAN (CHART) ---
              _buildProyeksiChart(theme),

              const SizedBox(height: 16),

              // --- TIPS UNTUK ANDA ---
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
                    Row(
                      children: const [
                        Icon(Icons.lightbulb_outline_rounded,
                            color: _mainColor, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Tips Untuk Anda',
                          style: TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Terus tingkatkan pengetahuan dan pertimbangan risiko sebelum mengambil keputusan investasi.',
                      style: TextStyle(
                          fontSize: 13, height: 1.5, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // --- BUTTONS ---
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.popUntil(
                          context, (route) => route.isFirst),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.mainColor,
                        side: BorderSide(color: Colors.grey.shade300),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Lihat Detail',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SimulasiSkenarioPage(
                              riskProfile: riskProfile,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.mainColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Simulasi Lagi',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // CHART PROYEKSI PERTUMBUHAN — clean & modern
  // ═══════════════════════════════════════════════════════════
  Widget _buildProyeksiChart(RiskProfileTheme theme) {
    final currencyFormat = NumberFormat.currency(
        locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
    const List<int> tahunList = [0, 5, 10, 15, 20];
    final spots = <FlSpot>[
      for (int i = 0; i < tahunList.length; i++)
        FlSpot(tahunList[i].toDouble(), _proyeksi(tahunList[i])),
    ];
    final maxY = spots.last.y * 1.25;
    final nilaiAkhir = spots.last.y;
    final kali = nilaiAkhir / _modalIlustrasi;
    const Color garisBiru = Color(0xFF5DADE2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Proyeksi Pertumbuhan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Modal ${currencyFormat.format(_modalIlustrasi)} · return ${(_returnRate * 100).toStringAsFixed(0)}%/tahun · profil ${theme.label}',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
        ),
        const SizedBox(height: 16),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      currencyFormat.format(nilaiAkhir),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${kali.toStringAsFixed(1)}× modal',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: garisBiru,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- Chart: gaya minimalis, grid putus-putus, garis biru muda ---
              SizedBox(
                height: 210,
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
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 26,
                          interval: 5,
                          getTitlesWidget: (value, meta) => Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'Th ${value.toInt()}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ),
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
                        getTooltipColor: (touchedSpot) => Colors.white,
                        tooltipRoundedRadius: 12,
                        tooltipBorder: BorderSide(
                            color: garisBiru.withOpacity(0.4), width: 1),
                        tooltipPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        getTooltipItems: (touchedSpots) => touchedSpots
                            .map((s) => LineTooltipItem(
                          'Tahun ke-${s.x.toInt()}\n',
                          TextStyle(
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w600,
                            fontSize: 10.5,
                          ),
                          children: [
                            TextSpan(
                              text: currencyFormat.format(s.y),
                              style: const TextStyle(
                                color: Color(0xFF0F172A),
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ))
                            .toList(),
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
                        dotData: FlDotData(show: false),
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
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Ilustrasi berdasarkan rata-rata historis, bukan jaminan hasil. Ketuk grafik untuk lihat detail per tahun.',
          style: TextStyle(
            fontSize: 10.5,
            color: Colors.grey.shade400,
          ),
        ),
      ],
    );
  }
}