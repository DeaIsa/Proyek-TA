import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:genzfin/transaksi/providers/transaksi_provider.dart';
import 'package:genzfin/transaksi/models/transaksi_model.dart';
import 'package:genzfin/currency_formatter.dart';
import 'package:genzfin/anggaran/providers/detail_anggaran_provider.dart';

class FilterResultPage extends StatefulWidget {
  final Map<String, dynamic> filterData;
  const FilterResultPage({super.key, required this.filterData});

  @override
  State<FilterResultPage> createState() => _FilterResultPageState();
}

class _FilterResultPageState extends State<FilterResultPage> {
  List<TransaksiModel> _filteredList = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyFilter();
    });
  }

  void _applyFilter() {
    final provider = Provider.of<TransaksiProvider>(context, listen: false);
    final detailAnggaranProvider = Provider.of<DetailAnggaranProvider>(context, listen: false);
    List<TransaksiModel> temp = List.from(provider.transaksiList);

    final f = widget.filterData;
    final jenis = f['jenisTransaksi'] as String?;
    final kategoriId = f['kategoriId'] as String?; // id anggaran
    final detailAnggaranId = f['detailAnggaranId'] as String?;
    final tglAwal = f['tanggalAwal'] as DateTime?;
    final tglAkhir = f['tanggalAkhir'] as DateTime?;
    final nominalMin = f['nominalMin'] as int?;
    final nominalMax = f['nominalMax'] as int?;
    final sorting = f['sorting'] as String?;

    // 1. Filter Jenis Transaksi
    if (jenis != null && jenis != "Semua") {
      temp = temp.where((trx) => trx.jenisTransaksi.toLowerCase() == jenis.toLowerCase()).toList();
    }

    // 2. Filter Tanggal
    if (tglAwal != null && tglAkhir != null) {
      temp = temp.where((trx) {
        final t = trx.tanggalTransaksi;
        final dateOnly = DateTime(t.year, t.month, t.day);
        final startOnly = DateTime(tglAwal.year, tglAwal.month, tglAwal.day);
        final endOnly = DateTime(tglAkhir.year, tglAkhir.month, tglAkhir.day);
        return dateOnly.isAfter(startOnly.subtract(const Duration(days: 1))) && 
               dateOnly.isBefore(endOnly.add(const Duration(days: 1)));
      }).toList();
    }

    // 3. Filter Nominal
    if (nominalMin != null) {
      temp = temp.where((trx) => trx.nominal >= nominalMin).toList();
    }
    if (nominalMax != null) {
      temp = temp.where((trx) => trx.nominal <= nominalMax).toList();
    }

    // 4. Filter Kategori / Detail Anggaran
    if (jenis != "Pemasukan") {
      if (detailAnggaranId != null) {
        temp = temp.where((trx) => trx.detailAnggaranId == detailAnggaranId).toList();
      } else if (kategoriId != null) {
        // Ambil semua detailAnggaran yang berinduk ke kategoriId
        final relevantDetails = detailAnggaranProvider.detailAnggaranList
            .where((da) => da.anggaranId == kategoriId)
            .map((da) => da.id)
            .toSet();
            
        temp = temp.where((trx) => relevantDetails.contains(trx.detailAnggaranId)).toList();
      }
    }

    // 5. Sorting
    if (sorting != null) {
      if (sorting == "Terbaru") {
        temp.sort((a, b) => b.tanggalTransaksi.compareTo(a.tanggalTransaksi));
      } else if (sorting == "Terlama") {
        temp.sort((a, b) => a.tanggalTransaksi.compareTo(b.tanggalTransaksi));
      } else if (sorting == "Nominal Terbesar") {
        temp.sort((a, b) => b.nominal.compareTo(a.nominal));
      } else if (sorting == "Nominal Terkecil") {
        temp.sort((a, b) => a.nominal.compareTo(b.nominal));
      }
    } else {
      temp.sort((a, b) => b.tanggalTransaksi.compareTo(a.tanggalTransaksi));
    }

    setState(() {
      _filteredList = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FDF9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Hero(
          tag: "filterTitle",
          child: Text(
            "Hasil Filter",
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _filteredList.isEmpty
            ? Center(
                child: Text(
                  'Tidak ada transaksi yang sesuai filter.',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              )
            : ListView.builder(
                itemCount: _filteredList.length,
                itemBuilder: (context, i) {
                  final trx = _filteredList[i];
                  final isIncome = trx.jenisTransaksi.toLowerCase() == 'pemasukan';
                  final iconData = isIncome ? Icons.arrow_downward : Icons.arrow_upward;
                  final iconColor = isIncome ? Colors.green : Colors.red;
                  final iconBg = isIncome ? Colors.green.shade50 : Colors.red.shade50;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: iconBg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(iconData, color: iconColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trx.judulTransaksi,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                trx.keterangan ?? "-",
                                style: GoogleFonts.poppins(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatRupiah(trx.nominal),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            color: iconColor,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}