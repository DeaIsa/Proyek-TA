import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:genzfin/halaman_pendukung/dashboard.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:genzfin/anggaran/providers/anggaran_provider.dart';

const Color kPrimaryGreen = Color(0xFF0A6847);
const Color kPrimaryGreenLight = Color(0xFF12A66E);
const Color kFieldFill = Color(0xFFF4F6F5);

class AlokasiCustomPage extends StatefulWidget {
  final int totalIncome;

  const AlokasiCustomPage({
    super.key,
    required this.totalIncome,
  });

  @override
  State<AlokasiCustomPage> createState() => _AlokasiCustomPageState();
}

class _AlokasiCustomPageState extends State<AlokasiCustomPage> {
  bool _isLoading = false;

  double _persenKebutuhan = 50;
  double _persenKeinginan = 30;
  double get _persenTabungan => 100 - _persenKebutuhan - _persenKeinginan;

  String _metodeAktif = '5-3-2';

  final List<_Preset> _presets = const [
    _Preset('5-3-2', 'Direkomendasikan', 50, 30),
    _Preset('7-3', 'Fokus Kebutuhan', 70, 30),
    _Preset('6-2-2', 'Seimbang', 60, 20),
  ];

  String _formatRupiah(int value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  void _applyPreset(_Preset p) {
    setState(() {
      _persenKebutuhan = p.kebutuhan;
      _persenKeinginan = p.keinginan;
      _metodeAktif = p.label;
    });
  }

  void _onKebutuhanChanged(double value) {
    setState(() {
      _persenKebutuhan = value;
      if (_persenKebutuhan + _persenKeinginan > 100) {
        _persenKeinginan = 100 - _persenKebutuhan;
      }
      _metodeAktif = 'custom';
    });
  }

  void _onKeinginanChanged(double value) {
    setState(() {
      _persenKeinginan = value;
      if (_persenKebutuhan + _persenKeinginan > 100) {
        _persenKebutuhan = 100 - _persenKeinginan;
      }
      _metodeAktif = 'custom';
    });
  }

  Future<void> _handleKonfirmasi() async {
    final int kebutuhan = (widget.totalIncome * _persenKebutuhan / 100).round();
    final int keinginan = (widget.totalIncome * _persenKeinginan / 100).round();
    final int investasi = widget.totalIncome - kebutuhan - keinginan;

    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      final String userId = supabase.auth.currentUser!.id;

      final anggaranProv = Provider.of<AnggaranProvider>(context, listen: false);
      final int selectedMonth = anggaranProv.selectedMonthIndex;
      final int selectedYear = anggaranProv.selectedYear;
      
      final now = DateTime.now();
      final selected = DateTime(selectedYear, selectedMonth, 1);
      final current = DateTime(now.year, now.month, 1);
      
      final isPastPeriod = selected.isBefore(current);
      
      debugPrint('NOW=$current');
      debugPrint('SELECTED=$selected');
      debugPrint('IS_PAST=$isPastPeriod');

      // Tolak hanya jika periode lebih lama dari bulan berjalan.
      if (isPastPeriod) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Periode ini telah berlalu. Silakan alokasikan untuk bulan berjalan atau mendatang."),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() {
          _isLoading = false;
        });
        return;
      }
      
      final periodeTerpilih = DateTime(selectedYear, selectedMonth, 1);
      final periodeAkhir = DateTime(selectedYear, selectedMonth + 1, 0, 23, 59, 59);

      final startOfMonth = periodeTerpilih.toIso8601String();
      final endOfMonth = periodeAkhir.toIso8601String();

      // =========================
      // SIMPAN KE ALOKASI_KEUANGAN
      // =========================
      debugPrint('CREATE ALOKASI selectedMonth=$selectedMonth selectedYear=$selectedYear');
      debugPrint('PERIODE INSERT = $periodeTerpilih');
      
      final alokasi = await supabase
          .from('alokasi_keuangan')
          .insert({
        'userid': userId,
        'metode': _metodeAktif,
        'total_pendapatan': widget.totalIncome,
      })
      .select()
      .single();

      final alokasiId = alokasi['id'];

      // =========================
      // SIMPAN KE DETAIL_ALOKASI
      // =========================
      final List<Map<String, dynamic>> detailAlokasiList = [
        {
          'alokasiid': alokasiId,
          'kategori': 'anggaran_primer',
          'nominal': kebutuhan,
        },
        {
          'alokasiid': alokasiId,
          'kategori': 'anggaran_sekunder',
          'nominal': keinginan,
        },
      ];

      if (investasi > 0) {
        detailAlokasiList.add({
          'alokasiid': alokasiId,
          'kategori': 'tabungan',
          'nominal': investasi,
        });
      }

      await supabase.from('detail_alokasi').insert(detailAlokasiList);

      // =========================
      // ANGGARAN (Time-bound GenZFin)
      // =========================
      final primer = await supabase
          .from('anggaran')
          .insert({
        'user_id': userId,
        'alokasiid': alokasiId,
        'nama_anggaran': 'Primer',
        'total_anggaran': kebutuhan,
        'sisa_total_anggaran': kebutuhan,
      })
      .select()
      .single();

      final sekunder = await supabase
          .from('anggaran')
          .insert({
        'user_id': userId,
        'alokasiid': alokasiId,
        'nama_anggaran': 'Sekunder',
        'total_anggaran': keinginan,
        'sisa_total_anggaran': keinginan,
      })
      .select()
      .single();


      // =========================
      // TABUNGAN WAJIB (Aman dari duplikasi)
      // =========================
      if (investasi > 0) {
        final cekTabungan = await supabase
            .from('tabungan')
            .select()
            .eq('user_id', userId)
            .eq('jenis_tabungan', 'investasi')
            .maybeSingle();

        if (cekTabungan != null) {
          // UPDATE saldo lama + investasi
          await supabase
              .from('tabungan')
              .update({
                'saldo': (cekTabungan['saldo'] as int) + investasi,
              })
              .eq('id', cekTabungan['id']);
        } else {
          // INSERT baru
          await supabase
              .from('tabungan')
              .insert({
                'user_id': userId,
                'jenis_tabungan': 'investasi',
                'nama_tabungan': 'Tabungan Investasi',
                'saldo': investasi,
                'target_nominal': investasi,
                'status': 'aktif',
              });
        }
      }

      // =========================
      // UPDATE PROFILE
      // =========================
      await supabase
          .from('profiles')
          .update({
        'sudahalokasi': true,
      }).eq(
        'id',
        userId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Alokasi berhasil disimpan!"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );

        await Provider.of<AnggaranProvider>(context, listen: false)
            .loadAnggaranByPeriode(
              selectedMonth,
              selectedYear,
            );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const DashboardPage(),
          ),
          (route) => false,
        );
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      debugPrint("======================");
      debugPrint("ERROR CREATE ALOKASI CUSTOM:");
      debugPrint(e.toString());
      debugPrint(stackTrace.toString());
      debugPrint("======================");
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal: $e"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final int kebutuhan = (widget.totalIncome * _persenKebutuhan / 100).round();
    final int keinginan = (widget.totalIncome * _persenKeinginan / 100).round();
    final int tabunganWajib = widget.totalIncome - kebutuhan - keinginan;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF7F9F8),
        foregroundColor: Colors.black,
        title: const Text(
          "Atur Alokasi Sendiri",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            // ── Kartu total pemasukan ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [kPrimaryGreen, kPrimaryGreenLight],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: kPrimaryGreen.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Total Pemasukan",
                    style: TextStyle(color: Colors.white.withOpacity(0.85)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatRupiah(widget.totalIncome),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Preset cepat ──
            const Text(
              "Preset Cepat",
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 70,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _presets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final p = _presets[index];
                  final bool isActive = _persenKebutuhan == p.kebutuhan &&
                      _persenKeinginan == p.keinginan;
                  return GestureDetector(
                    onTap: () => _applyPreset(p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isActive ? kPrimaryGreen : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isActive ? kPrimaryGreen : Colors.grey.shade300,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.label,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: isActive ? Colors.white : Colors.black87,
                            ),
                          ),
                          Text(
                            p.subtitle,
                            style: TextStyle(
                              fontSize: 11,
                              color: isActive
                                  ? Colors.white.withOpacity(0.85)
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 26),

            // ── Kartu pengaturan slider ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: kPrimaryGreen.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        "Atur Persentase",
                        style:
                            TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: kPrimaryGreen.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "Total selalu 100%",
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: kPrimaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSliderRow(
                    icon: Icons.shopping_cart_outlined,
                    label: "Kebutuhan Pokok",
                    persen: _persenKebutuhan,
                    nominal: kebutuhan,
                    color: kPrimaryGreen,
                    onChanged: _onKebutuhanChanged,
                  ),
                  _buildSliderRow(
                    icon: Icons.celebration_outlined,
                    label: "Keinginan & Hiburan",
                    persen: _persenKeinginan,
                    nominal: keinginan,
                    color: const Color(0xFFE8A33D),
                    onChanged: _onKeinginanChanged,
                  ),
                  _buildReadonlyRow(
                    icon: Icons.savings_outlined,
                    label: "Tabungan Wajib (otomatis)",
                    persen: _persenTabungan,
                    nominal: tabunganWajib,
                    color: const Color(0xFF2E86DE),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 3,
                  shadowColor: kPrimaryGreen.withOpacity(0.35),
                ),
                onPressed: _isLoading ? null : _handleKonfirmasi,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Konfirmasi & Selesai",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderRow({
    required IconData icon,
    required String label,
    required double persen,
    required int nominal,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
              ),
              Text(
                "${persen.round()}%",
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 14, color: color),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              thumbColor: color,
              inactiveTrackColor: color.withOpacity(0.15),
              overlayColor: color.withOpacity(0.15),
              trackHeight: 4,
            ),
            child: Slider(
              value: persen,
              min: 0,
              max: 100,
              divisions: 100,
              onChanged: onChanged,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              _formatRupiah(nominal),
              style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildReadonlyRow({
    required IconData icon,
    required String label,
    required double persen,
    required int nominal,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: kFieldFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${persen.round()}%",
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 14, color: color),
              ),
              Text(
                _formatRupiah(nominal),
                style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Preset {
  final String label;
  final String subtitle;
  final double kebutuhan;
  final double keinginan;

  const _Preset(this.label, this.subtitle, this.kebutuhan, this.keinginan);
}