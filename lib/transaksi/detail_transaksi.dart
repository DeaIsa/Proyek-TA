import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'transaksi_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class DetailTransaksiPage extends StatelessWidget {
  final String id;

  const DetailTransaksiPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    final trx = Provider.of<TransactionProvider>(context, listen: false).getById(id);

    if (trx == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Detail Transaksi"), backgroundColor: Colors.transparent, elevation: 0),
        body: Center(child: Text("Data tidak ditemukan", style: GoogleFonts.poppins())),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Detail Transaksi"), backgroundColor: Colors.transparent, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(trx.category, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(trx.description, style: GoogleFonts.poppins(color: Colors.grey.shade700)),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text("Jenis", style: GoogleFonts.poppins(color: Colors.grey.shade600)),
            Text(trx.type == 'income' ? 'Pemasukan' : 'Pengeluaran', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text("Jumlah", style: GoogleFonts.poppins(color: Colors.grey.shade600)),
            Text("Rp${trx.amount.toStringAsFixed(0)}", style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: trx.type=='income'?Colors.green:Colors.red)),
          ]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text("Tanggal", style: GoogleFonts.poppins(color: Colors.grey.shade600)),
            Text("${trx.date.toLocal().toString().substring(0, 10)}", style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 20),
          Text("Deskripsi", style: GoogleFonts.poppins(color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          Text(trx.description, style: GoogleFonts.poppins()),
        ]),
      ),
    );
  }
}