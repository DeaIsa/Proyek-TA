import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:finance_manager_ta/investasi/models/risk_profile_theme.dart';
import 'package:finance_manager_ta/investasi/models/modul_edukasi.dart';

/// Halaman Modul Edukasi — jalur belajar berurutan.
/// Kontennya STATIS (lihat models/modul_edukasi.dart), bukan dari Supabase
/// admin panel, karena kurikulum jarang berubah dan butuh urutan
/// locked/unlocked yang lebih gampang dikontrol lewat kode.
/// Progres user (modul mana yang sudah selesai) disimpan di
/// Supabase user_metadata['completed_modules'].
class ModulEdukasiListPage extends StatefulWidget {
  final String? riskProfile;

  const ModulEdukasiListPage({super.key, this.riskProfile});

  @override
  State<ModulEdukasiListPage> createState() => _ModulEdukasiListPageState();
}

class _ModulEdukasiListPageState extends State<ModulEdukasiListPage> {
  final List<ModulEdukasi> _daftarModul = ModulEdukasi.daftarModul();
  Set<String> _completedIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final user = Supabase.instance.client.auth.currentUser;
    final completed = (user?.userMetadata?['completed_modules'] as List?)
        ?.map((e) => e.toString())
        .toSet() ??
        <String>{};
    if (!mounted) return;
    setState(() {
      _completedIds = completed;
      _isLoading = false;
    });
  }

  Future<void> _tandaiSelesai(String modulId) async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final updated = Set<String>.from(_completedIds)..add(modulId);
    try {
      final existingMetadata = user.userMetadata ?? {};
      final updatedMetadata = Map<String, dynamic>.from(existingMetadata);
      updatedMetadata['completed_modules'] = updated.toList();
      await supabase.auth.updateUser(UserAttributes(data: updatedMetadata));
    } catch (e) {
      debugPrint('Gagal menyimpan progress modul: $e');
    }
    if (!mounted) return;
    setState(() => _completedIds = updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = RiskProfileTheme.fromLabel(widget.riskProfile ?? 'Moderat');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text('Modul Edukasi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: theme.mainColor))
          : ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Header info jalur belajar
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.lightBg,
              borderRadius: BorderRadius.circular(12),
              border:
              Border.all(color: theme.mainColor.withOpacity(0.15)),
            ),
            child: Row(
              children: [
                Icon(Icons.route_rounded,
                    color: theme.mainColor, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jalur Belajar: ${theme.label}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: theme.mainColor,
                        ),
                      ),
                      Text(
                        '${_daftarModul.length} modul • Mulai dari yang paling dasar',
                        style: TextStyle(
                            fontSize: 11.5, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Daftar modul berurutan
          ..._daftarModul.asMap().entries.map((entry) {
            final index = entry.key;
            final modul = entry.value;
            final status = ModulProgress.statusUntuk(
              index: index,
              daftarModul: _daftarModul,
              completedIds: _completedIds,
            );
            final isFirst = index == 0;
            final isLast = index == _daftarModul.length - 1;

            return _buildModulItem(
              theme: theme,
              modul: modul,
              status: status,
              index: index,
              isFirst: isFirst,
              isLast: isLast,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildModulItem({
    required RiskProfileTheme theme,
    required ModulEdukasi modul,
    required StatusModul status,
    required int index,
    required bool isFirst,
    required bool isLast,
  }) {
    final bool terkunci = status == StatusModul.terkunci;
    final bool selesai = status == StatusModul.selesai;
    final Color statusColor = terkunci
        ? Colors.grey.shade500
        : (selesai ? theme.mainColor : Colors.orange.shade700);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Garis jalur kiri + nomor
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: terkunci ? Colors.grey.shade300 : theme.mainColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: selesai
                        ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 16)
                        : Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: theme.mainColor.withOpacity(0.2),
                    ),
                  ),
                if (isLast) const SizedBox(height: 24),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Card konten
          Expanded(
            child: GestureDetector(
              onTap: () async {
                if (terkunci) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Selesaikan modul sebelumnya terlebih dahulu.'),
                    ),
                  );
                  return;
                }
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ModulDetailPage(
                      modul: modul,
                      nomor: index + 1,
                      theme: theme,
                      sudahSelesai: selesai,
                      onSelesai: () => _tandaiSelesai(modul.id),
                    ),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: terkunci ? Colors.grey.shade50 : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: terkunci
                      ? []
                      : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: terkunci
                                ? Colors.grey.shade200
                                : modul.iconBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            terkunci ? Icons.lock_outline_rounded : modul.icon,
                            size: 16,
                            color: terkunci
                                ? Colors.grey.shade500
                                : modul.iconColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          ModulProgress.labelUntuk(status),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${modul.materi.length} materi',
                          style: TextStyle(
                              fontSize: 10, color: Colors.grey.shade400),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      modul.judul,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: terkunci
                            ? Colors.grey.shade500
                            : const Color(0xFF1E293B),
                        height: 1.35,
                      ),
                    ),
                    if (!terkunci) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: theme.mainColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  selesai
                                      ? Icons.replay_rounded
                                      : Icons.menu_book_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  selesai ? 'Baca Lagi' : 'Mulai Belajar',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// HALAMAN DETAIL MODUL — nampilin daftar materi dalam 1 modul
// ═══════════════════════════════════════════════════════════
class ModulDetailPage extends StatelessWidget {
  final ModulEdukasi modul;
  final int nomor;
  final RiskProfileTheme theme;
  final bool sudahSelesai;
  final VoidCallback onSelesai;

  const ModulDetailPage({
    super.key,
    required this.modul,
    required this.nomor,
    required this.theme,
    required this.sudahSelesai,
    required this.onSelesai,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: Text(
          'Modul $nomor',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.mainColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'MODUL $nomor',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: theme.mainColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      modul.judul,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Daftar materi
                    ...modul.materi.asMap().entries.map((entry) {
                      final i = entry.key;
                      final materi = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${i + 1}. ${materi.judul}',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              materi.isi,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.6,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            if (materi.visualId != null)
                              MateriVisual(
                                  visualId: materi.visualId, theme: theme),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.lightBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.lightbulb_outline_rounded,
                                      size: 16, color: theme.mainColor),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      materi.inti,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: theme.mainColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Tombol selesai
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: sudahSelesai
                      ? () => Navigator.pop(context)
                      : () {
                    onSelesai();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.mainColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(
                      sudahSelesai ? Icons.arrow_back_rounded : Icons.check_rounded,
                      size: 18),
                  label: Text(
                    sudahSelesai ? 'Kembali' : 'Tandai Selesai',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700),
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
// ═══════════════════════════════════════════════════════════
// GRAFIK MATERI (digabung di sini, bukan file terpisah)
// ═══════════════════════════════════════════════════════════

/// Dispatcher: render grafik sesuai `visualId` dari MateriEdukasi.
/// Kalau visualId gak dikenali / null, return SizedBox.shrink() (gak nampilin apa-apa).
class MateriVisual extends StatelessWidget {
  final String? visualId;
  final RiskProfileTheme theme;

  const MateriVisual({super.key, required this.visualId, required this.theme});

  @override
  Widget build(BuildContext context) {
    switch (visualId) {
      case 'bunga_majemuk':
        return _BungaMajemukChart(theme: theme);
      case 'diversifikasi':
        return _DiversifikasiChart(theme: theme);
      case 'risiko_return':
        return _RisikoReturnChart(theme: theme);
      default:
        return const SizedBox.shrink();
    }
  }
}

Widget _chartWrapper({
  required String caption,
  required Widget child,
  required double height,
}) {
  return Container(
    margin: const EdgeInsets.only(top: 10, bottom: 4),
    padding: const EdgeInsets.fromLTRB(12, 16, 16, 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: height, child: child),
        const SizedBox(height: 8),
        Text(
          caption,
          style: TextStyle(
            fontSize: 10.5,
            color: Colors.grey.shade500,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════
// 1. BUNGA MAJEMUK — Bar chart: menabung biasa vs investasi
// ═══════════════════════════════════════════════════════════
class _BungaMajemukChart extends StatelessWidget {
  final RiskProfileTheme theme;
  const _BungaMajemukChart({required this.theme});

  // Ilustrasi: setoran Rp1.000.000/tahun.
  // Menabung biasa: cuma akumulasi setoran (tanpa bunga).
  // Investasi: tumbuh dengan asumsi return 8%/tahun (bunga majemuk).
  static const List<int> _tahun = [5, 10, 15, 20];
  static const double _setoranTahunan = 1.0; // dalam juta
  static const double _returnTahunan = 0.08;

  double _totalMenabung(int t) => _setoranTahunan * t;

  double _totalInvestasi(int t) {
    double total = 0;
    for (int i = 0; i < t; i++) {
      total = (total + _setoranTahunan) * (1 + _returnTahunan);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final maxY = _totalInvestasi(_tahun.last) * 1.15;

    return _chartWrapper(
      height: 190,
      caption:
      'Ilustrasi setoran Rp1 juta/tahun, asumsi return investasi 8%/tahun. Bukan jaminan hasil.',
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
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
                reservedSize: 26,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= _tahun.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Th ${_tahun[idx]}',
                      style: TextStyle(
                          fontSize: 10.5, color: Colors.grey.shade600),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(_tahun.length, (i) {
            final t = _tahun[i];
            return BarChartGroupData(
              x: i,
              barsSpace: 4,
              barRods: [
                BarChartRodData(
                  toY: _totalMenabung(t),
                  width: 10,
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(3),
                ),
                BarChartRodData(
                  toY: _totalInvestasi(t),
                  width: 10,
                  color: theme.mainColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 2. DIVERSIFIKASI — Pie chart contoh alokasi portofolio
// ═══════════════════════════════════════════════════════════
class _DiversifikasiChart extends StatelessWidget {
  final RiskProfileTheme theme;
  const _DiversifikasiChart({required this.theme});

  static const List<_Slice> _data = [
    _Slice('Reksadana Saham', 40, Color(0xFFC0392B)),
    _Slice('Obligasi', 30, Color(0xFFE67E22)),
    _Slice('Reksadana Pasar Uang', 20, Color(0xFF2E7D32)),
    _Slice('Emas', 10, Color(0xFFF1C40F)),
  ];

  @override
  Widget build(BuildContext context) {
    return _chartWrapper(
      height: 190,
      caption: 'Contoh ilustrasi alokasi, bukan rekomendasi personal.',
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 28,
                sections: _data
                    .map((s) => PieChartSectionData(
                  value: s.percent,
                  color: s.color,
                  title: '${s.percent.toInt()}%',
                  radius: 46,
                  titleStyle: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _data
                  .map((s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: s.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        s.label,
                        style: const TextStyle(fontSize: 10.5),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Slice {
  final String label;
  final double percent;
  final Color color;
  const _Slice(this.label, this.percent, this.color);
}

// ═══════════════════════════════════════════════════════════
// 3. RISIKO VS RETURN — Bar horizontal level risiko per instrumen
// ═══════════════════════════════════════════════════════════
class _RisikoReturnChart extends StatelessWidget {
  final RiskProfileTheme theme;
  const _RisikoReturnChart({required this.theme});

  static const List<_RiskItem> _data = [
    _RiskItem('Deposito', 1, Color(0xFF2E7D32)),
    _RiskItem('Obligasi', 2, Color(0xFF7CB342)),
    _RiskItem('Reksadana Campuran', 3, Color(0xFFE67E22)),
    _RiskItem('Saham', 4, Color(0xFFC0392B)),
  ];

  @override
  Widget build(BuildContext context) {
    return _chartWrapper(
      height: 190,
      caption: 'Semakin tinggi potensi return, umumnya semakin tinggi risikonya.',
      child: BarChart(
        BarChartData(
          maxY: 4.5,
          alignment: BarChartAlignment.spaceAround,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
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
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= _data.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _data[idx].label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 9.5, color: Colors.grey.shade600),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(_data.length, (i) {
            final item = _data[i];
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: item.level.toDouble(),
                  width: 22,
                  color: item.color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _RiskItem {
  final String label;
  final int level;
  final Color color;
  const _RiskItem(this.label, this.level, this.color);
}