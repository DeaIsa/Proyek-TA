import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'transaksi_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class StatistikPage extends StatelessWidget {
  const StatistikPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Statistik", style: GoogleFonts.poppins(fontWeight: FontWeight.w700)), backgroundColor: Colors.transparent, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: provider.transactions.isEmpty
            ? Center(child: Text("Belum ada data statistik.", style: GoogleFonts.poppins()))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("Total Income", style: GoogleFonts.poppins(color: Colors.grey.shade600)),
                const SizedBox(height: 6),
                Text("Rp ${provider.totalIncome.toStringAsFixed(0)}", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.green)),
                const SizedBox(height: 12),
                Text("Total Expense", style: GoogleFonts.poppins(color: Colors.grey.shade600)),
                const SizedBox(height: 6),
                Text("Rp ${provider.totalExpense.toStringAsFixed(0)}", style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.redAccent)),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView.builder(
                    itemCount: provider.transactions.length,
                    itemBuilder: (context, i) {
                      final t = provider.transactions[i];
                      return ListTile(
                        title: Text(t.category),
                        subtitle: Text(t.description),
                        trailing: Text("${t.type == 'income' ? '+' : '-'} Rp${t.amount.toStringAsFixed(0)}"),
                      );
                    },
                  ),
                ),
              ]),
      ),
    );
  }
}