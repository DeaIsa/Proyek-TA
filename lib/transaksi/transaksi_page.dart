import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'package:genzfin/anggaran/providers/detail_anggaran_provider.dart';
import 'package:genzfin/transaksi/services/ai_transaksi_service.dart';
import 'package:genzfin/transaksi/providers/transaksi_provider.dart';
import 'package:genzfin/transaksi/filter_modal.dart';
import 'package:genzfin/transaksi/filter_result_page.dart';
import 'package:genzfin/transaksi/tambah_transaksi.dart';
import 'package:genzfin/transaksi/detail_transaksi.dart';
import 'package:genzfin/currency_formatter.dart';
import 'package:genzfin/transaksi/ai_konfirmasi_modal.dart';
import 'package:genzfin/components/app_header2.dart';
import 'package:genzfin/components/app_footer2.dart';
import 'package:genzfin/components/app_drawer.dart';
import 'nlp/transaksi_nlp_service.dart';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> with SingleTickerProviderStateMixin {

  // ── Speech-to-text ──────────────────────────────────────────────────────────
  late stt.SpeechToText speech;
  bool _speechEnabled = false;
  bool isListening    = false;
  bool _isProcessing  = false;
  bool _isLoadingAi   = false;
  String _finalText   = "";

  late AnimationController _rippleController;

  // ── Lifecycle ───────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    speech = stt.SpeechToText();
    _initSpeech();
    Future.microtask(() {
      Provider.of<TransaksiProvider>(context, listen: false).getTransaksi();
      Provider.of<DetailAnggaranProvider>(context, listen: false)
          .getDetailAnggaran();
    });
  }

  @override
  void dispose() {
    if (isListening) speech.cancel();
    _rippleController.dispose();
    super.dispose();
  }

  // ── Speech: inisialisasi ────────────────────────────────────────────────────

  Future<void> _initSpeech() async {
    final available = await speech.initialize(
      onError: (error) {
        debugPrint("ERROR SPEECH = $error");
        if (!mounted) return;
        setState(() => isListening = false);
      },
      onStatus: (status) {
        debugPrint("STATUS SPEECH = $status");
        if (status == "notListening" || status == "done") {
          if (!mounted) return;
          setState(() => isListening = false);
          // Dihapus _maybeProcessResult(); karena menyebabkan trigger prematur
        }
      },
    );
    if (mounted) {
      setState(() => _speechEnabled = available);
    }
  }

  // ── Speech: mulai / berhenti ────────────────────────────────────────────────

  Future<void> _startListening() async {
    if (_isLoadingAi || _isProcessing) return;
    
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Izin mikrofon diperlukan untuk mencatat via suara.")),
        );
      }
      return;
    }

    if (!_speechEnabled || isListening) return;
    _finalText    = "";
    _isProcessing = false;
    setState(() => isListening = true);
    _rippleController.repeat();
    await speech.listen(
      localeId: 'id-ID',
      partialResults: true,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _finalText = result.recognizedWords;
        });
        debugPrint("HASIL = $_finalText");
        debugPrint("FINAL = ${result.finalResult}");
        if (result.finalResult) {
          _maybeProcessResult();
        }
      },
    );
  }

  Future<void> _stopListening() async {
    await speech.stop();
    _rippleController.stop();
    _rippleController.reset();
    if (!mounted) return;
    setState(() => isListening = false);
  }

  // ── Speech: proses hasil ────────────────────────────────────────────────────

  Future<void> _maybeProcessResult() async {
    if (_isProcessing) return;
    if (_finalText.trim().isEmpty) return;
    _isProcessing = true;
    final textToProcess = _finalText;
    
    // Matikan mic hardware secara eksplisit sebelum AI mengambil alih
    await _stopListening();
    
    // Jangan clear _finalText di sini agar bisa ditampilkan 'Memproses...'
    if (mounted) setState(() => _isLoadingAi = true);
    try {
      final hasilNlp = TransaksiNlpService.proses(textToProcess);
      final hasil = await AiTransaksiService().proses(textToProcess, hasilNlp: hasilNlp);
      debugPrint("JUDUL AI = ${hasil.judul}");
      debugPrint("NOMINAL AI = ${hasil.nominal}");
      if (!mounted) return;
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => AiKonfirmasiModal(
          judul: hasil.judul,
          nominal: hasil.nominal,
          jenisTransaksi: hasil.jenisTransaksi,
          tanggal: hasil.tanggal,
          kategori: hasil.kategori,
          detailAnggaran: hasil.detailAnggaran,
          confidence: hasil.confidence,
        ),
      );
    } catch (e) {
      debugPrint("ERROR PROSES AI = $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memproses ucapan, coba lagi.")),
      );
    } finally {
      _isProcessing = false;
      _finalText = ""; // Reset setelah semua proses AI dan Modal selesai
      if (mounted) setState(() => _isLoadingAi = false);
    }
  }

  // ── Navigation ──────────────────────────────────────────────────────────────

  void _openFilterPage() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const FilterModal(),
    );
    if (result != null) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => FilterResultPage(filterData: result as Map<String, dynamic>)),
      );
    }
  }

  void _openAddTransaksiModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const TambahTransaksiModal(),
    );
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransaksiProvider>(context);
    final detailAnggaranProvider = Provider.of<DetailAnggaranProvider>(context);

    // ── Kalkulasi data summary ────────────────────────────────────────────────
    final sekarang = DateTime.now();

    final bulanIni = provider.transaksiList.where((trx) =>
      trx.tanggalTransaksi.month == sekarang.month &&
      trx.tanggalTransaksi.year  == sekarang.year,
    ).toList();
    final pengeluaranBulanIni = bulanIni.where((trx) => trx.jenisTransaksi == 'pengeluaran').toList();
    final totalPengeluaranBulanIni = pengeluaranBulanIni.fold<int>(0, (sum, trx) => sum + trx.nominal);

    final pemasukanBulanIni = bulanIni.where((trx) => trx.jenisTransaksi == 'pemasukan').toList();
    final totalPemasukanBulanIni = pemasukanBulanIni.fold<int>(0, (sum, trx) => sum + trx.nominal);

    final mingguIni = provider.transaksiList.where((trx) =>
      trx.tanggalTransaksi.isAfter(
        sekarang.subtract(const Duration(days: 7)),
      ),
    ).toList();
    final pengeluaranMingguIni = mingguIni.where((trx) => trx.jenisTransaksi == 'pengeluaran').toList();
    final totalMingguIni = pengeluaranMingguIni.fold<int>(0, (sum, trx) => sum + trx.nominal);

    final bulanLaluRef = DateTime(sekarang.year, sekarang.month - 1, 1);

    final bulanLalu = provider.transaksiList.where((trx) =>
      trx.tanggalTransaksi.month == bulanLaluRef.month &&
      trx.tanggalTransaksi.year  == bulanLaluRef.year,
    ).toList();
    
    final pengeluaranBulanLalu = bulanLalu.where((trx) => trx.jenisTransaksi == 'pengeluaran').toList();
    final totalPengeluaranBulanLalu = pengeluaranBulanLalu.fold<int>(0, (sum, trx) => sum + trx.nominal);

    final pemasukanBulanLalu = bulanLalu.where((trx) => trx.jenisTransaksi == 'pemasukan').toList();
    final totalPemasukanBulanLalu = pemasukanBulanLalu.fold<int>(0, (sum, trx) => sum + trx.nominal);

    final mingguLalu = provider.transaksiList.where((trx) =>
      trx.tanggalTransaksi.isAfter(sekarang.subtract(const Duration(days: 14))) &&
      trx.tanggalTransaksi.isBefore(sekarang.subtract(const Duration(days: 7))),
    ).toList();
    final pengeluaranMingguLalu = mingguLalu.where((trx) => trx.jenisTransaksi == 'pengeluaran').toList();
    final totalMingguLalu = pengeluaranMingguLalu.fold<int>(0, (sum, trx) => sum + trx.nominal);

    return Scaffold(
      backgroundColor: const Color(0xFFF6FDF9),

      // ── AppBar (konsisten dengan halaman Investasi) ──────────────────────────
      appBar: const AppHeader(title: "Transaksi"),

      // ── Drawer (konsisten dengan halaman Investasi) ──────────────────────────
      drawer: const AppDrawer(),

      // ── Body ──────────────────────────────────────────────────────────────
      body: CustomScrollView(
        slivers: [

          // ── Section: Distribusi Kategori ─────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: _buildKategoriChart(pengeluaranBulanIni, detailAnggaranProvider),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [

                  // Card kiri: Pengeluaran
                  Expanded(
                    child: _buildSummaryCard(
                      label: "Pengeluaran Bulan ini",
                      jumlahTransaksi: pengeluaranBulanIni.length,
                      total: totalPengeluaranBulanIni,
                      trendLabel: _hitungPersentase(
                        totalPengeluaranBulanIni,
                        totalPengeluaranBulanLalu,
                        "bulan lalu",
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Card kanan: Pemasukan
                  Expanded(
                    child: _buildSummaryCard(
                      label: "Pemasukan Bulan ini",
                      jumlahTransaksi: pemasukanBulanIni.length,
                      total: totalPemasukanBulanIni,
                      trendLabel: _hitungPersentase(
                        totalPemasukanBulanIni,
                        totalPemasukanBulanLalu,
                        "bulan lalu",
                      ),
                      isIncome: true,
                    ),
                  ),

                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // ── Section: Ringkasan Keuangan ──────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildInsightCard(
                mingguIni: pengeluaranMingguIni,
                bulanIni: pengeluaranBulanIni,
                detailAnggaranProvider: detailAnggaranProvider,
                totalMingguIni: totalMingguIni,
                totalMingguLalu: totalMingguLalu,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),

          // ── Section: Header "Recent" + search ───────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search, color: Colors.black87),
                    onPressed: _openFilterPage,
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 4)),

          if (provider.isLoading)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildLoadingState(),
            )
          else if (provider.transaksiList.isEmpty)
            // Empty state — teks + ikon ilustrasi
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final trx = provider.transaksiList[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: _animatedTransactionCard(trx, i),
                  );
                },
                childCount: provider.transaksiList.length,
              ),
            ),

          // Ruang bawah agar item terakhir tidak tertutup FAB
          const SliverToBoxAdapter(child: SizedBox(height: 100)),

        ],
      ),

      // ── FAB ───────────────────────────────────────────────────────────────
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isListening || _isLoadingAi) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  children: [
                    Text(
                      _isLoadingAi ? "Memproses..." : (_finalText.isEmpty ? "Sedang mendengarkan..." : _finalText),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontStyle: _finalText.isEmpty || _isLoadingAi ? FontStyle.italic : FontStyle.normal,
                        color: _isLoadingAi ? const Color(0xFF3B82F6) : const Color(0xFF111827),
                        fontWeight: _isLoadingAi ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnimatedBuilder(
                  animation: _rippleController,
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isListening && !_isLoadingAi) ...[
                          Container(
                            width: 56 + (40 * _rippleController.value),
                            height: 56 + (40 * _rippleController.value),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.red.withOpacity(0.4 * (1.0 - _rippleController.value)),
                            ),
                          ),
                          Container(
                            width: 56 + (20 * _rippleController.value),
                            height: 56 + (20 * _rippleController.value),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.red.withOpacity(0.6 * (1.0 - _rippleController.value)),
                            ),
                          ),
                        ],
                        child!,
                      ],
                    );
                  },
                  child: FloatingActionButton(
                    heroTag: "mic",
                    onPressed: _isLoadingAi
                        ? null
                        : isListening
                            ? _stopListening
                            : _startListening,
                    backgroundColor: isListening
                        ? const Color(0xFFFFEBEE)
                        : Colors.white,
                    child: _isLoadingAi
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.black54,
                            ),
                          )
                        : Icon(
                            isListening ? Icons.stop : Icons.mic,
                            color: isListening ? Colors.red : Colors.black87,
                          ),
                  ),
                ),
                FloatingActionButton(
                  heroTag: "add",
                  onPressed: _openAddTransaksiModal,
                  backgroundColor: const Color(0xFF2ECC71),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),

      // ── Bottom navbar (konsisten dengan halaman Investasi) ──────────────────
      bottomNavigationBar: AppFooter(
        onHomeTap: () => Navigator.pushReplacementNamed(context, '/dashboard'),
      ),
    );
  }

  // ── Builder: chart distribusi kategori ────────────────────────────────────
  Widget _buildKategoriChart(
    List<dynamic> bulanIni,
    DetailAnggaranProvider detailAnggaranProvider,
  ) {
    final containerDecoration = BoxDecoration(
      color: const Color(0xFFEEF2FF),
      borderRadius: BorderRadius.circular(24),
    );

    // Detail anggaran masih dimuat & belum ada data sama sekali → skeleton.
    if (detailAnggaranProvider.isLoading &&
        detailAnggaranProvider.detailAnggaranList.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: containerDecoration,
        height: 160,
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    // Belum ada transaksi bulan ini sama sekali.
    if (bulanIni.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: containerDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Distribusi Pengeluaran per Kategori",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Belum ada transaksi bulan ini.",
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      );
    }

    final totals = _kategoriTotals(bulanIni, detailAnggaranProvider);
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.take(5).toList();
    final maxValue = top.first.value;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: containerDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            "Distribusi Pengeluaran per Kategori",
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1A2E),
            ),
          ),

          Text(
            "Bulan ini",
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: const Color(0xFF6B7280),
            ),
          ),

          const SizedBox(height: 18),

          for (final e in top)
            _kategoriBarRow(nama: e.key, nominal: e.value, maxValue: maxValue),

        ],
      ),
    );
  }

  // Baris satu kategori: nama + nominal di atas, bar proporsional di bawah.
  Widget _kategoriBarRow({
    required String nama,
    required int nominal,
    required int maxValue,
  }) {
    final ratio = maxValue == 0 ? 0.0 : nominal / maxValue;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A2E),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRupiah(nominal),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: const Color(0xFFDDE3F7),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF3B82F6),
              ),
            ),
          ),
        ],
      ),
    );
  }

   Map<String, int> _kategoriTotals(
    List<dynamic> transaksiList,
    DetailAnggaranProvider detailAnggaranProvider,
  ) {
    final Map<String, int> totals = {};
    for (final trx in transaksiList) {
      if (trx.jenisTransaksi != 'pengeluaran') continue;
      final detail = detailAnggaranProvider.getById(trx.detailAnggaranId ?? "");
      final nama = detail?.namaKategori ?? "Lainnya";
      final nominal = trx.nominal as int;
      totals[nama] = (totals[nama] ?? 0) + nominal;
    }
    return totals;
  }

  // ── Builder: summary card ─────────────────────────────────────────────────
 Widget _buildSummaryCard({
    required String label,
    required int jumlahTransaksi,
    required int total,
    required String trendLabel,
    bool isIncome = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Label periode
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
            ),
          ),

          const SizedBox(height: 6),

          // Nominal — data live dari provider
          Text(
            formatRupiah(total),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111827),
            ),
          ),

          const SizedBox(height: 6),
          Text(
            trendLabel,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: _trendColor(trendLabel, isIncome),
            ),
          ),

        ],
      ),
    );
  }

  // ── Helper: persentase perubahan (real, tanpa data dummy) ────────────────
  String _hitungPersentase(int totalSekarang, int totalSebelumnya, String periodeLabel) {
    if (totalSebelumnya == 0) {
      return "Belum ada data $periodeLabel";
    }
    final selisih = totalSekarang - totalSebelumnya;
    final persen = (selisih / totalSebelumnya) * 100;
    if (persen.round() == 0) {
      return "Tidak ada perubahan dibanding $periodeLabel";
    }
    final arah = persen > 0 ? "Naik" : "Turun";
    return "$arah ${persen.abs().toStringAsFixed(0)}% dibanding $periodeLabel";
  }

  Color _trendColor(String trendLabel, bool isIncome) {
    if (trendLabel.startsWith("Naik")) return isIncome ? const Color(0xFF16A34A) : const Color(0xFFEF4444);
    if (trendLabel.startsWith("Turun")) return isIncome ? const Color(0xFFEF4444) : const Color(0xFF16A34A);
    return const Color(0xFF6B7280);
  }

  // ── Builder: ringkasan keuangan (dulu "Insight Minggu Ini") ───────────────

  Widget _buildInsightCard({
    required List<dynamic> mingguIni,
    required List<dynamic> bulanIni,
    required DetailAnggaranProvider detailAnggaranProvider,
    required int totalMingguIni,
    required int totalMingguLalu,
  }) {
    final insights = _generateInsights(
      mingguIni: mingguIni,
      bulanIni: bulanIni,
      detailAnggaranProvider: detailAnggaranProvider,
      totalMingguIni: totalMingguIni,
      totalMingguLalu: totalMingguLalu,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text("✨", style: TextStyle(fontSize: 20)),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  "Ringkasan Keuangan Minggu Ini",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF92400E),
                  ),
                ),

                const SizedBox(height: 6),

                if (insights.isEmpty)
                  Text(
                    "Belum cukup data transaksi minggu ini untuk ditampilkan.",
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFFB45309),
                    ),
                  )
                else
                  for (final teks in insights)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        "•  $teks",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFFB45309),
                          height: 1.4,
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

  List<String> _generateInsights({
    required List<dynamic> mingguIni,
    required List<dynamic> bulanIni,
    required DetailAnggaranProvider detailAnggaranProvider,
    required int totalMingguIni,
    required int totalMingguLalu,
  }) {
    final List<String> hasil = [];

    // 1) Kategori terbesar minggu ini
    if (mingguIni.isNotEmpty) {
      final totals = _kategoriTotals(mingguIni, detailAnggaranProvider);
      final entries = totals.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final top = entries.first;
      hasil.add(
        "Pengeluaran terbesar minggu ini berasal dari kategori ${top.key} "
        "sebesar ${formatRupiah(top.value)}.",
      );
    }

    // 2) Primer vs sekunder (bulan ini) — hanya kalau kategori terisi
    if (bulanIni.isNotEmpty) {
      final Map<String, int> jenisTotals = {};
      for (final trx in bulanIni) {
        final detail = detailAnggaranProvider.getById(trx.detailAnggaranId);
        final jenis = (detail?.kategori ?? "").toLowerCase().trim();
        if (jenis.isEmpty) continue;
        final nominal = trx.nominal as int;
        jenisTotals[jenis] = (jenisTotals[jenis] ?? 0) + nominal;
      }
      final totalJenis = jenisTotals.values.fold<int>(0, (a, b) => a + b);
      if (totalJenis > 0) {
        final entries = jenisTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final dominan = entries.first;
        final persen = (dominan.value / totalJenis) * 100;
        hasil.add(
          "Sebagian besar pengeluaran bulan ini (${persen.toStringAsFixed(0)}%) "
          "berada pada kebutuhan ${dominan.key}.",
        );
      }
    }

    // 3) Tren minggu ini vs minggu lalu — hanya kalau ada data pembanding
    if (totalMingguLalu > 0) {
      final selisih = totalMingguIni - totalMingguLalu;
      final persen = (selisih / totalMingguLalu) * 100;
      if (persen.round() != 0) {
        final arah = persen > 0 ? "meningkat" : "menurun";
        hasil.add(
          "Pengeluaran minggu ini $arah ${persen.abs().toStringAsFixed(0)}% "
          "dibanding minggu lalu.",
        );
      }
    }

    // 4) Frekuensi transaksi minggu ini
    if (mingguIni.isNotEmpty) {
      hasil.add(
        "Anda melakukan transaksi sebanyak ${mingguIni.length} kali minggu ini.",
      );
    }

    // 5) Hari dengan pengeluaran terbesar minggu ini
    if (mingguIni.isNotEmpty) {
      final Map<int, int> perHari = {};
      for (final trx in mingguIni) {
        final wd = trx.tanggalTransaksi.weekday as int;
        final nominal = trx.nominal as int;
        perHari[wd] = (perHari[wd] ?? 0) + nominal;
      }
      final entries = perHari.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final hariTerbesar = entries.first.key;
      hasil.add(
        "Hari dengan pengeluaran terbesar minggu ini adalah hari "
        "${_namaHari(hariTerbesar)}.",
      );
    }

    // Batasi maksimal 3 supaya tetap bisa dipahami cepat, prioritas urutan
    // di atas (kategori terbesar > primer/sekunder > tren > frekuensi > hari).
    return hasil.take(3).toList();
  }

  String _namaHari(int weekday) {
    const nama = [
      "Senin", "Selasa", "Rabu", "Kamis", "Jumat", "Sabtu", "Minggu",
    ];
    return nama[(weekday - 1).clamp(0, 6)];
  }

  // ── Builder: transaction card ─────────────────────────────────────────────
  // Animasi, GestureDetector, dan Navigator.push tidak berubah sama sekali.
  // Yang berubah: spacing, typography, radius, shadow, ikon avatar, badge.

  Widget _animatedTransactionCard(dynamic trx, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 20.0, end: 0.0),
      duration: Duration(milliseconds: 350 + (index * 30)),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, value),
          child: Opacity(
            opacity: (1 - (value / 20)).clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailTransaksiPage(id: trx.id),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF3F4F6)),
            // Shadow lebih flat dari sebelumnya — sesuai Figma
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // ── Ikon avatar ──────────────────────────────────────────────
              // Diperkecil 52→44, radius lebih bulat 14→12
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: trx.jenisTransaksi == 'pemasukan' ? const Color(0xFFE7F8ED) : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  trx.jenisTransaksi == 'pemasukan' ? Icons.arrow_downward : Icons.payments_outlined,
                  color: trx.jenisTransaksi == 'pemasukan' ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
                  size: 20,
                ),
              ),

              const SizedBox(width: 12),

              // ── Tengah: judul + keterangan + tanggal ─────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // Judul transaksi
                    Text(
                      trx.judulTransaksi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF111827),
                      ),
                    ),

                    // Keterangan — hanya tampil kalau tidak kosong,
                    // tidak lagi menampilkan placeholder "Tidak ada keterangan"
                    if (trx.keterangan?.isNotEmpty == true) ...[
                      const SizedBox(height: 2),
                      Text(
                        trx.keterangan!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ],

                    const SizedBox(height: 4),

                    // Tanggal — format lebih ringkas
                    Text(
                      "${trx.tanggalTransaksi.day}/${trx.tanggalTransaksi.month}/${trx.tanggalTransaksi.year}",
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),

                  ],
                ),
              ),

              const SizedBox(width: 12),

              // ── Kanan: nominal + badge ───────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Nominal — diperkecil dari 15→13 agar tidak overflow
                  // di layar sempit, warna merah tetap sama
                  Text(
                    "${trx.jenisTransaksi == 'pemasukan' ? '+' : '-'} ${formatRupiah(trx.nominal)}",
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: trx.jenisTransaksi == 'pemasukan' ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Badge "Pengeluaran" / "Pemasukan" — lebih tipis, padding lebih ketat
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: trx.jenisTransaksi == 'pemasukan' ? const Color(0xFFE7F8ED) : const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      trx.jenisTransaksi == 'pemasukan' ? "Pemasukan" : "Pengeluaran",
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: trx.jenisTransaksi == 'pemasukan' ? const Color(0xFF16A34A) : const Color(0xFFEF4444),
                      ),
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

  // ── Builder: loading state ────────────────────────────────────────────────
  // Menggunakan provider.isLoading yang sudah ada — tidak ada logic baru.
  // Shimmer manual dengan 4 placeholder card untuk UX yang lebih baik
  // dibanding spinner tunggal di tengah layar.

  Widget _buildLoadingState() {
    return Column(
      children: List.generate(4, (i) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const SizedBox(width: 14),
                // Placeholder avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 12),
                // Placeholder teks
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 12,
                        width: 120,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 10,
                        width: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Builder: empty state ──────────────────────────────────────────────────
  // Sebelumnya hanya teks saja. Ditambah ikon dan CTA yang lebih jelas.
  // Tidak ada logic baru — onPressed memanggil _openAddTransaksiModal()
  // yang sudah ada.

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // Ikon ilustrasi
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 36,
                color: Color(0xFF16A34A),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "Belum ada transaksi",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF111827),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "Catat pengeluaran pertama kamu dengan tombol + di bawah",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF6B7280),
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // CTA button — memanggil function yang sudah ada
            TextButton.icon(
              onPressed: _openAddTransaksiModal,
              icon: const Icon(Icons.add, size: 18, color: Color(0xFF16A34A)),
              label: Text(
                "Tambah Transaksi",
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF16A34A),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}