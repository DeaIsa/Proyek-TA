import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:genzfin/transaksi/providers/transaksi_provider.dart';
import 'package:genzfin/anggaran/providers/anggaran_provider.dart';
import 'package:genzfin/transaksi/services/kategori_service.dart';
import 'package:genzfin/tabungan/services/tabungan_service.dart';
import 'package:genzfin/currency_formatter.dart';

// ─────────────────────────────────────────────────────────────────────────
// AI KONFIRMASI MODAL
// ─────────────────────────────────────────────────────────────────────────

class AiKonfirmasiModal extends StatefulWidget {
  final String judul;
  final int nominal;
  final String? jenisTransaksi;
  final String? tanggal;
  final String? kategori;
  final String? detailAnggaran;
  final double? confidence;

  const AiKonfirmasiModal({
    super.key,
    required this.judul,
    required this.nominal,
    this.jenisTransaksi,
    this.tanggal,
    this.kategori,
    this.detailAnggaran,
    this.confidence,
  });

  @override
  State<AiKonfirmasiModal> createState() => _AiKonfirmasiModalState();
}

class _AiKonfirmasiModalState extends State<AiKonfirmasiModal> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController judulController;
  late TextEditingController nominalController;

  final TextEditingController keteranganController = TextEditingController();
  
  String jenisTransaksi = 'pengeluaran'; // 'pemasukan' | 'pengeluaran'
  String tujuanPemasukan = 'anggaran'; // 'anggaran' atau 'tabungan'
  String? selectedDetailAnggaranId;
  String? originalAiDetailAnggaranId;
  String? selectedTabunganId;

  bool isLoadingKategori = true;
  List<Map<String, dynamic>> kategoriList = [];
  List<dynamic> tabunganList = [];
  DateTime tanggalTransaksi = DateTime.now();
  bool isAiRecommendation = false;

  // ── Design tokens ──
  static const Color _primaryGreen = Color(0xFF16A34A);
  static const Color _primaryGreenDark = Color(0xFF15803D);
  static const Color _softGreenBg = Color(0xFFE7F8ED);
  static const Color _fieldFill = Color(0xFFF7F9FA);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _textDark = Color(0xFF111827);
  static const Color _textGray = Color(0xFF6B7280);

  @override
  void initState() {
    super.initState();

    judulController = TextEditingController(text: widget.judul);
    nominalController = TextEditingController(text: widget.nominal.toString());

    if (widget.jenisTransaksi != null) {
      jenisTransaksi = widget.jenisTransaksi!.toLowerCase() == 'pemasukan' 
          ? 'pemasukan' 
          : 'pengeluaran';
    }

    if (widget.tanggal != null) {
      try {
        tanggalTransaksi = DateTime.parse(widget.tanggal!);
      } catch (e) {
        debugPrint("Gagal parse tanggal: \${widget.tanggal}");
      }
    }

    loadData();
  }

  Future<void> loadData() async {
    try {
      final dataKategori = await KategoriService().getKategoriUser();
      final dataTabungan = await TabunganService().getTabungan();

      if (mounted) {
        setState(() {
          kategoriList = dataKategori;
          tabunganList = dataTabungan;
          isLoadingKategori = false;

          // Kumpulkan kecocokan
          final match = kategoriList.where((k) {
            final namaDB = (k['nama_kategori'] ?? '').toString().toLowerCase();
            
            // Cek detail anggaran AI
            if (widget.detailAnggaran != null && widget.detailAnggaran!.isNotEmpty) {
              final aiDet = widget.detailAnggaran!.toLowerCase();
              if (namaDB.contains(aiDet) || aiDet.contains(namaDB)) return true;
            }
            
            // Jika detail tidak tembus, coba fallback dari kategori AI
            if (widget.kategori != null && widget.kategori!.isNotEmpty) {
              final aiKat = widget.kategori!.toLowerCase();
              if (namaDB.contains(aiKat) || aiKat.contains(namaDB)) return true;
            }
            
            return false;
          }).toList();

          // PENGAMANAN FATAL:
          // Auto-select berdasarkan nilai confidence dan hasil matching
          final double conf = widget.confidence ?? 1.0;
          if (match.length == 1) {
            if (conf >= 0.50) {
              selectedDetailAnggaranId = match.first['id'];
              originalAiDetailAnggaranId = selectedDetailAnggaranId;
              isAiRecommendation = true;
            } else {
              // Confidence terlalu rendah (< 0.50), biarkan user memilih sendiri
              selectedDetailAnggaranId = null;
              originalAiDetailAnggaranId = null;
              isAiRecommendation = false;
            }
          } else {
            // Jika match > 1 (ambigu) atau kosong, biarkan user memilih sendiri
            selectedDetailAnggaranId = null;
            originalAiDetailAnggaranId = null;
            isAiRecommendation = false;
          }
        });
      }
    } catch (e) {
      debugPrint("Error loading categories or savings: \$e");
      if (mounted) {
        setState(() {
          isLoadingKategori = false;
        });
      }
    }
  }

  @override
  void dispose() {
    judulController.dispose();
    nominalController.dispose();
    keteranganController.dispose();
    super.dispose();
  }

  // ── Helper UI: dekorasi field seragam ──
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
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _borderColor),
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
                // ── Drag handle ──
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

                // ── Header: icon + judul + subjudul ──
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
                        Icons.auto_awesome,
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
                            "Konfirmasi Transaksi",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: _textDark,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            "Periksa hasil deteksi AI sebelum disimpan",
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

                // ── JUDUL ──
                TextFormField(
                  controller: judulController,
                  style: const TextStyle(fontSize: 14, color: _textDark),
                  decoration: _fieldDecoration(
                    label: "Judul Transaksi",
                    icon: Icons.edit_note_rounded,
                    hintText: "Contoh: Makan siang",
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Judul wajib diisi";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 14),

                // ── NOMINAL ──
                TextFormField(
                  controller: nominalController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _fieldDecoration(
                    label: "Nominal",
                    icon: Icons.payments_outlined,
                    hintText: "0",
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Nominal wajib diisi";
                    }
                    return null;
                  },
                ),

                AnimatedBuilder(
                  animation: nominalController,
                  builder: (context, _) {
                    final parsed = int.tryParse(nominalController.text);
                    if (parsed == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 6, left: 4),
                      child: Text(
                        formatRupiah(parsed),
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

                // ── JENIS TRANSAKSI ──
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

                // ── TUJUAN PEMASUKAN ──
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

                // ── DYNAMIC DROPDOWN ──
                if (isLoadingKategori)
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
                        strokeWidth: 2.4,
                        color: _primaryGreen,
                      ),
                    ),
                  )
                else if (jenisTransaksi == 'pengeluaran' ||
                    (jenisTransaksi == 'pemasukan' &&
                        tujuanPemasukan == 'anggaran'))
                  DropdownButtonFormField<String>(
                    value: selectedDetailAnggaranId,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: _primaryGreen,
                    ),
                    isExpanded: true,
                    style: const TextStyle(
                      fontSize: 14,
                      color: _textDark,
                      fontWeight: FontWeight.w500,
                    ),
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    decoration: _fieldDecoration(
                      label: "Kategori",
                      icon: Icons.account_balance_wallet_outlined,
                      hintText: "Pilih kategori anggaran",
                    ),
                    items: kategoriList.map((e) {
                      return DropdownMenuItem<String>(
                        value: e['id'],
                        child: Text(
                          "${e['nama_kategori']} (${e['jenis_kategori']})",
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDetailAnggaranId = value;
                        if (value != null && value == originalAiDetailAnggaranId) {
                          isAiRecommendation = true;
                        } else {
                          isAiRecommendation = false;
                        }
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return "Pilih anggaran";
                      }
                      return null;
                    },
                  ),
                  if (jenisTransaksi == 'pengeluaran' ||
                      (jenisTransaksi == 'pemasukan' &&
                          tujuanPemasukan == 'anggaran'))
                    if (isAiRecommendation)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("✨", style: TextStyle(fontSize: 12)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                "Dipilih otomatis berdasarkan analisis AI. Anda dapat mengubahnya bila diperlukan.",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _primaryGreenDark.withOpacity(0.8),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                if (jenisTransaksi == 'pemasukan' &&
                    tujuanPemasukan == 'tabungan')
                  DropdownButtonFormField<String>(
                    value: selectedTabunganId,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: _primaryGreen,
                    ),
                    isExpanded: true,
                    style: const TextStyle(
                      fontSize: 14,
                      color: _textDark,
                      fontWeight: FontWeight.w500,
                    ),
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    decoration: _fieldDecoration(
                      label: "Tabungan",
                      icon: Icons.savings_outlined,
                      hintText: "Pilih tabungan",
                    ),
                    items: tabunganList.map((e) {
                      return DropdownMenuItem<String>(
                        value: e['id'].toString(),
                        child: Text(
                          "${e['nama_tabungan']}",
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedTabunganId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return "Pilih tabungan";
                      }
                      return null;
                    },
                  ),

                const SizedBox(height: 14),

                // ── KETERANGAN ──
                TextFormField(
                  controller: keteranganController,
                  maxLines: 4,
                  minLines: 3,
                  style: const TextStyle(fontSize: 14, color: _textDark),
                  decoration: _fieldDecoration(
                    label: "Keterangan",
                    icon: Icons.notes_rounded,
                    hintText: "Tambahkan catatan (opsional)",
                  ),
                ),

                const SizedBox(height: 14),

                // ── TANGGAL ──
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: tanggalTransaksi,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: Theme.of(context).colorScheme.copyWith(
                                  primary: _primaryGreen,
                                ),
                          ),
                          child: child!,
                        );
                      },
                    );

                    if (picked != null) {
                      setState(() {
                        tanggalTransaksi = picked;
                      });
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
                                "Tanggal",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _textGray,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tanggalTransaksi
                                    .toString()
                                    .substring(0, 10),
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

                // ── TOMBOL AKSI ──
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
                          "Batal",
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
                                if (!_formKey.currentState!.validate()) {
                                  return;
                                }

                                await provider.tambahTransaksi(
                                  jenisTransaksi: jenisTransaksi,
                                  judulTransaksi: judulController.text,
                                  nominal: int.parse(nominalController.text),
                                  tanggalTransaksi: tanggalTransaksi,
                                  detailAnggaranId: (jenisTransaksi == 'pengeluaran' ||
                                          tujuanPemasukan == 'anggaran')
                                      ? selectedDetailAnggaranId
                                      : null,
                                  tabunganId: (jenisTransaksi == 'pemasukan' &&
                                          tujuanPemasukan == 'tabungan')
                                      ? selectedTabunganId
                                      : null,
                                  keterangan: keteranganController.text,
                                  sumberInput: 'voice',
                                );

                                if (context.mounted) {
                                  Provider.of<AnggaranProvider>(context, listen: false).fetchAnggaran();
                                  Navigator.pop(context, true);
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryGreen,
                          disabledBackgroundColor:
                              _primaryGreen.withOpacity(0.5),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shadowColor: Colors.transparent,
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
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.save_rounded, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    "Simpan",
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