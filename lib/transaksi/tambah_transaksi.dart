import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:genzfin/transaksi/providers/transaksi_provider.dart';
import 'package:genzfin/anggaran/providers/anggaran_provider.dart';
import 'package:genzfin/anggaran/services/detail_anggaran_service.dart';
import 'package:genzfin/tabungan/services/tabungan_service.dart';
import 'package:genzfin/currency_formatter.dart';

class TambahTransaksiModal extends StatefulWidget {
  const TambahTransaksiModal({super.key});

  @override
  State<TambahTransaksiModal> createState() =>
      _TambahTransaksiModalState();
}

class _TambahTransaksiModalState
    extends State<TambahTransaksiModal> {
  final _formKey = GlobalKey<FormState>();

  final _titleC = TextEditingController();
  final _amountC = TextEditingController();
  final _descC = TextEditingController();

  DateTime tanggalTransaksi = DateTime.now();

  String jenisTransaksi = 'pengeluaran'; // 'pemasukan' | 'pengeluaran'
  String tujuanPemasukan = 'anggaran'; // 'anggaran' | 'tabungan'
  String? selectedDetailAnggaranId;
  String? selectedTabunganId;

  List<Map<String, dynamic>> semuaKategori = [];
  List<dynamic> semuaTabungan = [];

  bool isLoadingKategori = true;

  // =======================
  // DESIGN TOKEN
  // =======================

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
    loadData();
  }

  Future<void> loadData() async {
    try {
      final dataKategori = await DetailAnggaranService().getDetailAnggaran();
      final dataTabungan = await TabunganService().getTabungan();

      setState(() {
        semuaKategori = dataKategori;
        semuaTabungan = dataTabungan;
        isLoadingKategori = false;
      });
    } catch (e) {
      debugPrint("Error loading categories or savings: $e");
      setState(() {
        isLoadingKategori = false;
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
      hintStyle: const TextStyle(
        color: Color(0xFFAEB4BB),
        fontSize: 13,
      ),
      labelStyle: const TextStyle(
        color: _textGray,
        fontSize: 13,
      ),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(
          left: 4,
          right: 8,
        ),
        child: Icon(
          icon,
          color: _primaryGreen,
          size: 20,
        ),
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 40,
        minHeight: 40,
      ),
      filled: true,
      fillColor: _fieldFill,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: _borderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: _borderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: _primaryGreen,
          width: 1.6,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFEF4444),
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFEF4444),
          width: 1.6,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        Provider.of<TransaksiProvider>(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 14,
          bottom:
              MediaQuery.of(context).viewInsets.bottom +
                  20,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius:
                          BorderRadius.circular(10),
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
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.add_card_rounded,
                        color: _primaryGreen,
                        size: 22,
                      ),
                    ),

                    const SizedBox(width: 12),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          Text(
                            "Tambah Transaksi",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight:
                                  FontWeight.w700,
                              color: _textDark,
                            ),
                          ),

                          SizedBox(height: 2),

                          Text(
                            "Tambahkan transaksi baru secara manual",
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
                // ===========================
                // JUDUL TRANSAKSI
                // ===========================

                TextFormField(
                  controller: _titleC,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _textDark,
                  ),
                  decoration: _fieldDecoration(
                    label: "Nama Transaksi",
                    icon: Icons.edit_note_rounded,
                    hintText: "Contoh : Makan Siang",
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return "Nama transaksi wajib diisi";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 14),

                // ===========================
                // NOMINAL
                // ===========================

                TextFormField(
                  controller: _amountC,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _textDark,
                  ),
                  decoration: _fieldDecoration(
                    label: "Nominal",
                    icon: Icons.payments_outlined,
                    hintText: "0",
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return "Nominal wajib diisi";
                    }
                    return null;
                  },
                ),

                AnimatedBuilder(
                  animation: _amountC,
                  builder: (context, _) {
                    final nominal =
                        int.tryParse(_amountC.text);

                    if (nominal == null) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(
                        top: 6,
                        left: 4,
                      ),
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

                // ===========================
                // JENIS TRANSAKSI
                // ===========================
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

                // ===========================
                // TUJUAN PEMASUKAN
                // ===========================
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

                // ===========================
                // DROPDOWN TARGET
                // ===========================

                if (isLoadingKategori)
                  Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _fieldFill,
                      borderRadius:
                          BorderRadius.circular(16),
                      border: Border.all(
                        color: _borderColor,
                      ),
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
                    value: selectedDetailAnggaranId,
                    isExpanded: true,
                    dropdownColor: Colors.white,
                    borderRadius:
                        BorderRadius.circular(16),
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
                      label: "Anggaran",
                      icon: Icons.account_balance_wallet_outlined,
                      hintText: "Pilih kategori anggaran",
                    ),
                    items: semuaKategori.map((item) {
                      return DropdownMenuItem<String>(
                        value: item["id"].toString(),
                        child: Text(
                          "${item["nama_kategori"]} (${item["jenis_kategori"]})",
                          overflow:
                              TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDetailAnggaranId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return "Pilih anggaran";
                      }
                      return null;
                    },
                  )
                else if (jenisTransaksi == 'pemasukan' &&
                    tujuanPemasukan == 'tabungan')
                  DropdownButtonFormField<String>(
                    value: selectedTabunganId,
                    isExpanded: true,
                    dropdownColor: Colors.white,
                    borderRadius:
                        BorderRadius.circular(16),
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
                      label: "Tabungan",
                      icon: Icons.savings_outlined,
                      hintText: "Pilih tabungan",
                    ),
                    items: semuaTabungan.map((item) {
                      return DropdownMenuItem<String>(
                        value: item["id"].toString(),
                        child: Text(
                          "${item["nama_tabungan"]}",
                          overflow:
                              TextOverflow.ellipsis,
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

                // ===========================
                // KETERANGAN
                // ===========================

                TextFormField(
                  controller: _descC,
                  minLines: 3,
                  maxLines: 4,
                  style: const TextStyle(
                    fontSize: 14,
                    color: _textDark,
                  ),
                  decoration: _fieldDecoration(
                    label: "Keterangan",
                    icon: Icons.notes_rounded,
                    hintText: "Tambahkan catatan (opsional)",
                  ),
                ),

                const SizedBox(height: 14),

                // ===========================
                // TANGGAL
                // ===========================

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
                            colorScheme: Theme.of(context)
                                .colorScheme
                                .copyWith(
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
                      borderRadius:
                          BorderRadius.circular(16),
                      border: Border.all(
                        color: _borderColor,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _softGreenBg,
                            borderRadius:
                                BorderRadius.circular(12),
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
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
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
                                  fontWeight:
                                      FontWeight.w600,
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

                // ===========================
                // BUTTON SIMPAN
                // ===========================

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: provider.isLoading
                        ? null
                        : () async {
                            if (!_formKey.currentState!
                                .validate()) {
                              return;
                            }

                            await provider.tambahTransaksi(
                              jenisTransaksi: jenisTransaksi,
                              judulTransaksi: _titleC.text,
                              nominal: int.parse(_amountC.text),
                              tanggalTransaksi: tanggalTransaksi,
                              detailAnggaranId: (jenisTransaksi == 'pengeluaran' ||
                                      tujuanPemasukan == 'anggaran')
                                  ? selectedDetailAnggaranId
                                  : null,
                              tabunganId: (jenisTransaksi == 'pemasukan' &&
                                      tujuanPemasukan == 'tabungan')
                                  ? selectedTabunganId
                                  : null,
                              keterangan: _descC.text,
                            );

                            if (context.mounted) {
                              Provider.of<AnggaranProvider>(context, listen: false).fetchAnggaran();
                              Navigator.pop(context, true);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _primaryGreen,
                      disabledBackgroundColor:
                          _primaryGreen.withOpacity(
                              0.5),
                      foregroundColor:
                          Colors.white,
                      elevation: 0,
                      shadowColor:
                          Colors.transparent,
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(
                                16),
                      ),
                    ),
                    child: provider.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.4,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.save_rounded,
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Simpan Transaksi",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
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