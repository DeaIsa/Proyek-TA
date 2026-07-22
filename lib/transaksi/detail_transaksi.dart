import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:genzfin/transaksi/providers/transaksi_provider.dart';
import 'package:genzfin/anggaran/services/detail_anggaran_service.dart';
import 'package:genzfin/tabungan/services/tabungan_service.dart';
import 'package:genzfin/tabungan/providers/tabungan_provider.dart';
import 'package:genzfin/anggaran/providers/detail_anggaran_provider.dart';
import 'package:genzfin/currency_formatter.dart';

// ─────────────────────────────────────────────────────────────────────────────
// HALAMAN DETAIL TRANSAKSI
// ─────────────────────────────────────────────────────────────────────────────

class DetailTransaksiPage extends StatelessWidget {
  final String id;

  const DetailTransaksiPage({
    super.key,
    required this.id,
  });

  // ── Design tokens ──
  static const Color _primaryGreen     = Color(0xFF16A34A);
  static const Color _softGreenBg      = Color(0xFFDCFCE7);
  static const Color _bgPage           = Color(0xFFF6FDF9);

  String _dapatkanTujuanLabel(BuildContext context, dynamic trx) {
    if (trx.jenisTransaksi == 'pemasukan') {
      if (trx.tabunganId != null) {
        try {
          final tabunganProvider = Provider.of<TabunganProvider>(context, listen: false);
          final tabungan = tabunganProvider.tabunganList.firstWhere(
            (e) => e['id'] == trx.tabunganId,
            orElse: () => null,
          );
          if (tabungan != null) {
            return "Tabungan: ${tabungan['nama_tabungan']}";
          }
        } catch (_) {}
        return "Tabungan";
      } else if (trx.detailAnggaranId != null) {
        try {
          final detailAnggaranProvider = Provider.of<DetailAnggaranProvider>(context, listen: false);
          final detail = detailAnggaranProvider.getById(trx.detailAnggaranId!);
          if (detail != null) {
            return "Anggaran: ${detail.namaKategori}";
          }
        } catch (_) {}
        return "Anggaran";
      }
    } else {
      if (trx.detailAnggaranId != null) {
        try {
          final detailAnggaranProvider = Provider.of<DetailAnggaranProvider>(context, listen: false);
          final detail = detailAnggaranProvider.getById(trx.detailAnggaranId!);
          if (detail != null) {
            return "Anggaran: ${detail.namaKategori}";
          }
        } catch (_) {}
        return "Anggaran";
      }
    }
    return "-";
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransaksiProvider>(context);

    // Get the transaction, if it was deleted, return a blank scaffold or pop
    final hasTrx = provider.transaksiList.any((e) => e.id == id);
    if (!hasTrx) {
      return const Scaffold(
        body: Center(child: Text("Transaksi tidak ditemukan")),
      );
    }

    final trx = provider.transaksiList.firstWhere(
      (e) => e.id == id,
    );

    final isAiVoice = trx.sumberInput.toLowerCase().contains('ai') ||
        trx.sumberInput.toLowerCase().contains('voice');

    final tanggalFormatted =
        '${trx.tanggalTransaksi.day.toString().padLeft(2, '0')}/'
        '${trx.tanggalTransaksi.month.toString().padLeft(2, '0')}/'
        '${trx.tanggalTransaksi.year}';

    final Color textAmountColor = trx.jenisTransaksi == 'pemasukan'
        ? const Color(0xFF16A34A)
        : const Color(0xFFEF4444);

    return Scaffold(
      backgroundColor: _bgPage,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 16,
              color: Color(0xFF111827),
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detail Transaksi',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF111827),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header: ikon + judul transaksi ──
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: trx.jenisTransaksi == 'pemasukan'
                          ? const Color(0xFFE7F8ED)
                          : const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      trx.jenisTransaksi == 'pemasukan'
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      color: trx.jenisTransaksi == 'pemasukan'
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFEF4444),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trx.judulTransaksi,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatRupiah(trx.nominal),
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: textAmountColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Card: detail informasi ──
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [

                  // Nominal
                  _buildDetailRow(
                    icon: Icons.payments_outlined,
                    label: 'Nominal',
                    value: formatRupiah(trx.nominal),
                    valueColor: textAmountColor,
                    isFirst: true,
                  ),

                  _buildDivider(),

                  // Jenis Transaksi
                  _buildDetailRow(
                    icon: Icons.swap_horiz_rounded,
                    label: 'Jenis Transaksi',
                    value: trx.jenisTransaksi == 'pemasukan' ? 'Pemasukan' : 'Pengeluaran',
                    valueColor: textAmountColor,
                  ),

                  _buildDivider(),

                  // Tujuan
                  _buildDetailRow(
                    icon: Icons.track_changes_rounded,
                    label: 'Tujuan',
                    value: _dapatkanTujuanLabel(context, trx),
                  ),

                  _buildDivider(),

                  // Tanggal
                  _buildDetailRow(
                    icon: Icons.calendar_month_rounded,
                    label: 'Tanggal',
                    value: tanggalFormatted,
                  ),

                  _buildDivider(),

                  // Sumber Input dengan badge
                  _buildSumberRow(isAiVoice: isAiVoice, sumber: trx.sumberInput),

                  _buildDivider(),

                  // Keterangan
                  _buildDetailRow(
                    icon: Icons.notes_rounded,
                    label: 'Keterangan',
                    value: (trx.keterangan?.isNotEmpty == true)
                        ? trx.keterangan!
                        : '-',
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Tombol Hapus Transaksi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Hapus Transaksi"),
                        content: const Text("Apakah Anda yakin ingin menghapus transaksi ini? Efek pada anggaran atau tabungan akan dibatalkan."),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text("Batal"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await provider.hapusTransaksi(trx.id);
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    }
                  },
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                  label: const Text("Hapus Transaksi Ini", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showEditModal(context, trx),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.edit_rounded, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Edit Transaksi',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        isFirst ? 18 : 14,
        16,
        isLast ? 18 : 14,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Color(0xFFE7F8ED),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _primaryGreen, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF6B7280),
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? const Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSumberRow({
    required bool isAiVoice,
    required String sumber,
  }) {
    final Color badgeBg    = isAiVoice ? const Color(0xFFEDE9FE) : const Color(0xFFDCFCE7);
    final Color badgeText  = isAiVoice ? const Color(0xFF7C3AED) : const Color(0xFF16A34A);
    final IconData badgeIcon = isAiVoice ? Icons.mic_rounded : Icons.edit_rounded;
    final String badgeLabel  = isAiVoice ? 'AI Voice' : 'Manual';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Color(0xFFE7F8ED),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.input_rounded,
              color: _primaryGreen,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Sumber Input',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF6B7280),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(badgeIcon, size: 13, color: badgeText),
                const SizedBox(width: 5),
                Text(
                  badgeLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: badgeText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      indent: 64,
      endIndent: 16,
      color: Color(0xFFF3F4F6),
    );
  }

  void _showEditModal(BuildContext context, dynamic trx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditTransaksiModal(trx: trx),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MODAL EDIT TRANSAKSI
// ─────────────────────────────────────────────────────────────────────────────

class _EditTransaksiModal extends StatefulWidget {
  final dynamic trx;

  const _EditTransaksiModal({required this.trx});

  @override
  State<_EditTransaksiModal> createState() => _EditTransaksiModalState();
}

class _EditTransaksiModalState extends State<_EditTransaksiModal> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleC;
  late TextEditingController _amountC;
  late TextEditingController _descC;
  late DateTime _tanggal;

  late String jenisTransaksi;
  late String tujuanPemasukan;
  String? _selectedDetailAnggaranId;
  String? _selectedTabunganId;

  List<Map<String, dynamic>> _semuaKategori = [];
  List<dynamic> _semuaTabungan = [];
  bool _isLoadingData = true;

  // Design tokens
  static const Color _primaryGreen     = Color(0xFF16A34A);
  static const Color _primaryGreenDark = Color(0xFF15803D);
  static const Color _softGreenBg      = Color(0xFFE7F8ED);
  static const Color _fieldFill        = Color(0xFFF7F9FA);
  static const Color _borderColor      = Color(0xFFE5E7EB);
  static const Color _textDark         = Color(0xFF111827);
  static const Color _textGray         = Color(0xFF6B7280);

  @override
  void initState() {
    super.initState();
    _titleC  = TextEditingController(text: widget.trx.judulTransaksi);
    _amountC = TextEditingController(text: widget.trx.nominal.toString());
    _descC   = TextEditingController(text: widget.trx.keterangan ?? '');
    _tanggal = widget.trx.tanggalTransaksi;

    jenisTransaksi = widget.trx.jenisTransaksi;
    if (jenisTransaksi == 'pemasukan' && widget.trx.tabunganId != null) {
      tujuanPemasukan = 'tabungan';
      _selectedTabunganId = widget.trx.tabunganId;
    } else {
      tujuanPemasukan = 'anggaran';
      _selectedDetailAnggaranId = widget.trx.detailAnggaranId;
    }

    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final dataKategori = await DetailAnggaranService().getDetailAnggaran();
      final dataTabungan = await TabunganService().getTabungan();
      if (!mounted) return;
      setState(() {
        _semuaKategori = dataKategori;
        _semuaTabungan = dataTabungan;
        _isLoadingData = false;
      });
    } catch (e) {
      debugPrint("Error loading data: $e");
      if (!mounted) return;
      setState(() {
        _isLoadingData = false;
      });
    }
  }

  @override
  void dispose() {
    _titleC.dispose();
    _amountC.dispose();
    _descC.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFFAEB4BB), fontSize: 13),
      labelStyle: const TextStyle(color: _textGray, fontSize: 13),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 4, right: 8),
        child: Icon(icon, color: _primaryGreen, size: 20),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      filled: true,
      fillColor: _fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _primaryGreen, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransaksiProvider>(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 14,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _softGreenBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: _primaryGreen,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Edit Transaksi',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Perbarui informasi transaksi',
                            style: TextStyle(
                              fontSize: 12,
                              color: _textGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Judul
                TextFormField(
                  controller: _titleC,
                  style: const TextStyle(fontSize: 14, color: _textDark),
                  decoration: _fieldDecoration(
                    label: 'Nama Transaksi',
                    icon: Icons.edit_note_rounded,
                    hintText: 'Contoh: Makan Siang',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Nama transaksi wajib diisi';
                    return null;
                  },
                ),

                const SizedBox(height: 14),

                // Nominal
                TextFormField(
                  controller: _amountC,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textDark,
                  ),
                  decoration: _fieldDecoration(
                    label: 'Nominal',
                    icon: Icons.payments_outlined,
                    hintText: '0',
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Nominal wajib diisi';
                    if (int.tryParse(v) == null) return 'Masukkan angka yang valid';
                    return null;
                  },
                ),

                AnimatedBuilder(
                  animation: _amountC,
                  builder: (context, _) {
                    final nominal = int.tryParse(_amountC.text);
                    if (nominal == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 6, left: 4),
                      child: Text(
                        formatRupiah(nominal),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _primaryGreenDark,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 14),

                // Jenis Transaksi
                const Text(
                  "Jenis Transaksi",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _textGray,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text("Pengeluaran")),
                        selected: jenisTransaksi == 'pengeluaran',
                        selectedColor: Colors.red.shade100,
                        labelStyle: TextStyle(
                          color: jenisTransaksi == 'pengeluaran'
                              ? Colors.red.shade700
                              : _textGray,
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              jenisTransaksi = 'pengeluaran';
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text("Pemasukan")),
                        selected: jenisTransaksi == 'pemasukan',
                        selectedColor: _softGreenBg,
                        labelStyle: TextStyle(
                          color: jenisTransaksi == 'pemasukan'
                              ? _primaryGreenDark
                              : _textGray,
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              jenisTransaksi = 'pemasukan';
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Tujuan Pemasukan
                if (jenisTransaksi == 'pemasukan') ...[
                  const Text(
                    "Tujuan Pemasukan",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _textGray,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text("Anggaran")),
                          selected: tujuanPemasukan == 'anggaran',
                          selectedColor: _softGreenBg,
                          labelStyle: TextStyle(
                            color: tujuanPemasukan == 'anggaran'
                                ? _primaryGreenDark
                                : _textGray,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                tujuanPemasukan = 'anggaran';
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text("Tabungan")),
                          selected: tujuanPemasukan == 'tabungan',
                          selectedColor: _softGreenBg,
                          labelStyle: TextStyle(
                            color: tujuanPemasukan == 'tabungan'
                                ? _primaryGreenDark
                                : _textGray,
                            fontWeight: FontWeight.bold,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                tujuanPemasukan = 'tabungan';
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],

                // Dynamic Dropdown (Anggaran / Tabungan)
                if (_isLoadingData)
                  Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _fieldFill,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _borderColor),
                    ),
                    child: const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: _primaryGreen,
                        strokeWidth: 2.4,
                      ),
                    ),
                  )
                else if (jenisTransaksi == 'pengeluaran' ||
                    (jenisTransaksi == 'pemasukan' &&
                        tujuanPemasukan == 'anggaran'))
                  DropdownButtonFormField<String>(
                    value: _semuaKategori.any(
                          (k) => k['id'].toString() == _selectedDetailAnggaranId,
                        )
                        ? _selectedDetailAnggaranId
                        : null,
                    isExpanded: true,
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: _primaryGreen,
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      color: _textDark,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: _fieldDecoration(
                      label: 'Anggaran',
                      icon: Icons.account_balance_wallet_outlined,
                      hintText: 'Pilih kategori anggaran',
                    ),
                    items: _semuaKategori.map((item) {
                      return DropdownMenuItem<String>(
                        value: item['id'].toString(),
                        child: Text(
                          '${item["nama_kategori"]} (${item["jenis_kategori"]})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedDetailAnggaranId = value);
                    },
                    validator: (value) {
                      if (value == null) return 'Pilih anggaran';
                      return null;
                    },
                  )
                else if (jenisTransaksi == 'pemasukan' &&
                    tujuanPemasukan == 'tabungan')
                  DropdownButtonFormField<String>(
                    value: _semuaTabungan.any(
                          (t) => t['id'].toString() == _selectedTabunganId,
                        )
                        ? _selectedTabunganId
                        : null,
                    isExpanded: true,
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: _primaryGreen,
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      color: _textDark,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: _fieldDecoration(
                      label: 'Tabungan',
                      icon: Icons.savings_outlined,
                      hintText: 'Pilih tabungan',
                    ),
                    items: _semuaTabungan.map((item) {
                      return DropdownMenuItem<String>(
                        value: item['id'].toString(),
                        child: Text(
                          '${item["nama_tabungan"]}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedTabunganId = value);
                    },
                    validator: (value) {
                      if (value == null) return 'Pilih tabungan';
                      return null;
                    },
                  ),

                const SizedBox(height: 14),

                // Keterangan
                TextFormField(
                  controller: _descC,
                  minLines: 3,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 14, color: _textDark),
                  decoration: _fieldDecoration(
                    label: 'Keterangan',
                    icon: Icons.notes_rounded,
                    hintText: 'Tambahkan catatan (opsional)',
                  ),
                ),

                const SizedBox(height: 14),

                // Tanggal
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _tanggal,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: Theme.of(context)
                                .colorScheme
                                .copyWith(primary: _primaryGreen),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setState(() => _tanggal = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _fieldFill,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _borderColor),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _softGreenBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.calendar_month_rounded,
                            color: _primaryGreen,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tanggal',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _textGray,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _tanggal.toString().substring(0, 10),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: _textGray,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // Tombol aksi
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _textDark,
                          side: const BorderSide(color: _borderColor),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) return;

                                await provider.updateTransaksi(
                                  id: widget.trx.id,
                                  jenisTransaksiBaru: jenisTransaksi,
                                  judulTransaksi: _titleC.text,
                                  nominalBaru: int.parse(_amountC.text),
                                  tanggalTransaksi: _tanggal,
                                  detailAnggaranIdBaru: (jenisTransaksi == 'pengeluaran' ||
                                          tujuanPemasukan == 'anggaran')
                                      ? _selectedDetailAnggaranId
                                      : null,
                                  tabunganIdBaru: (jenisTransaksi == 'pemasukan' &&
                                          tujuanPemasukan == 'tabungan')
                                      ? _selectedTabunganId
                                      : null,
                                  keterangan: _descC.text.isEmpty
                                      ? null
                                      : _descC.text,
                                );

                                if (context.mounted) {
                                  Navigator.pop(context); // tutup modal
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryGreen,
                          disabledBackgroundColor:
                              _primaryGreen.withOpacity(0.5),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: provider.isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.4,
                                  backgroundColor: Colors.transparent,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.save_rounded, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    'Simpan',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}