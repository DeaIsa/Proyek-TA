import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'transaksi_provider.dart';

class FilterResultPage extends StatelessWidget {
  const FilterResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final results = provider.filteredList;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Hero(
          tag: "filterTitle",
          child: Text("Hasil Filter",
              style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w700)),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: results.isEmpty
        ? Center(
          child: Text(
            'Tidak ada transaksi yang sesuai filter.',
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[700]),
            textAlign: TextAlign.center,
          ),
        )
        : ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, i) {
                  final trx = results[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0,6))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: trx.type == 'income' ? Colors.green.shade50 : Colors.red.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(trx.type == 'income' ? Icons.arrow_downward : Icons.arrow_upward, color: Colors.black54),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(trx.category, style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(trx.description, style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 13)),
                          ]),
                        ),
                        Text(
                          "${trx.type == 'income' ? '+' : '-'} Rp${trx.amount.toStringAsFixed(0)}",
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: trx.type=='income'?Colors.green:Colors.red),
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