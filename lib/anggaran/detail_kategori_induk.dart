import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:genzfin/anggaran/providers/anggaran_provider.dart';
import 'package:genzfin/transaksi/providers/transaksi_provider.dart';
import 'package:genzfin/currency_formatter.dart';
import 'widgets/subkategori_item.dart';

class DetailKategoriIndukPage extends StatelessWidget {
  final String title;

  const DetailKategoriIndukPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final anggaranProv = Provider.of<AnggaranProvider>(context);
    final transaksiProv = Provider.of<TransaksiProvider>(context);

    final isPrimer = title.toLowerCase() == "primer";

    final limitAwal = isPrimer ? anggaranProv.limitAwalPrimer : anggaranProv.limitAwalSekunder;
    final danaTambahan = isPrimer ? anggaranProv.danaTambahanPrimer : anggaranProv.danaTambahanSekunder;
    final totalAnggaran = isPrimer ? anggaranProv.totalAnggaranPrimer : anggaranProv.totalAnggaranSekunder;
    final terpakai = isPrimer ? anggaranProv.terpakaiPrimer : anggaranProv.terpakaiSekunder;
    final sisa = isPrimer ? anggaranProv.sisaAnggaranPrimer : anggaranProv.sisaAnggaranSekunder;

    final List<Map<String, dynamic>> subkategoriList = isPrimer 
        ? anggaranProv.primerSubkategori 
        : anggaranProv.sekunderSubkategori;

    debugPrint("========== DETAIL ==========");
    debugPrint("limitAwalPrimer = ${anggaranProv.limitAwalPrimer}");
    debugPrint("limitAwalSekunder = ${anggaranProv.limitAwalSekunder}");
    debugPrint("totalAnggaranPrimer = ${anggaranProv.totalAnggaranPrimer}");
    debugPrint("totalAnggaranSekunder = ${anggaranProv.totalAnggaranSekunder}");
    debugPrint("terpakaiPrimer = ${anggaranProv.terpakaiPrimer}");
    debugPrint("terpakaiSekunder = ${anggaranProv.terpakaiSekunder}");

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Detail Kategori $title",
          style: GoogleFonts.poppins(
            color: const Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. MACRO SUMMARY CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Sisa Anggaran (Highlight)
                    const Text(
                      "Sisa Anggaran",
                      style: TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatRupiah(sisa),
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(color: Color(0xFFF1F5F9), thickness: 1.5),
                    const SizedBox(height: 16),

                    // Rincian Kalkulasi
                    _buildCalcRow("Limit Awal", limitAwal, isPositive: true),
                    const SizedBox(height: 8),
                    _buildCalcRow("Dana Tambahan", danaTambahan, isPositive: true),
                    const SizedBox(height: 8),
                    const Divider(color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 8),
                    _buildCalcRow("Total Anggaran", totalAnggaran, isBold: true),
                    const SizedBox(height: 8),
                    _buildCalcRow("Terpakai", terpakai, isNegative: true),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 2. DAFTAR SUBKATEGORI
              Text(
                "Subkategori $title",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 16),
              if (subkategoriList.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text(
                      "Belum ada subkategori",
                      style: TextStyle(color: Color(0xFF94A3B8)),
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Column(
                      children: subkategoriList.map((e) => SubKategoriItem(data: e)).toList(),
                    ),
                  ),
                ),


            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalcRow(String label, int value, {bool isPositive = false, bool isNegative = false, bool isBold = false}) {
    Color valColor = const Color(0xFF1E293B);
    String prefix = "";
    if (isPositive) {
      prefix = "+ ";
      valColor = const Color(0xFF10B981);
    } else if (isNegative) {
      prefix = "- ";
      valColor = const Color(0xFFEF4444);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            color: isBold ? const Color(0xFF1E293B) : const Color(0xFF64748B),
          ),
        ),
        Text(
          "$prefix${formatRupiah(value)}",
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valColor,
          ),
        ),
      ],
    );
  }
}
