// transaksi_page.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/app_header2.dart';
import '../components/app_drawer.dart';
import '../components/app_footer2.dart';
import 'transaksi_provider.dart';
import 'tambah_transaksi.dart';
import 'detail_transaksi.dart';
import 'filter_modal.dart';
import 'filter_result_page.dart';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> with SingleTickerProviderStateMixin {
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;
  int _currentIndex = 2; // index transaksi di footer

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _fabAnimation = Tween<double>(begin: -6, end: 6).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.easeInOut),
    );
    _fabController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  Future<void> _openFilterPage() async {
    final result = await showModalBottomSheet<Map<String, dynamic>?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => const FilterModal(),
    );

    if (result != null) {
      String? typeRaw = result["type"] as String?;
      String? normType;
      if (typeRaw != null) {
        final t = typeRaw.toLowerCase();
        if (t == 'income' || t == 'expense') normType = t;
      }

      final categoryRaw = result["category"] as String?;

      Provider.of<TransactionProvider>(context, listen: false).applyFilter(
        type: normType,
        category: categoryRaw,
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FilterResultPage()),
      );
    }
  }

  void _onNavTapped(int index) {
    setState(() => _currentIndex = index);

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, "/tabungan");
        break;
      case 1:
        Navigator.pushReplacementNamed(context, "/anggaran");
        break;
      case 2:
        Navigator.pushReplacementNamed(context, "/transaksi");
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TransactionProvider>(
      create: (_) => TransactionProvider(),
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,

        // HEADER
        appBar: const AppHeader(title: "Transaksi"),

        // DRAWER
        drawer: const AppDrawer(),

        body: Consumer<TransactionProvider>(
          builder: (context, provider, _) {
            final weekly = provider.weeklySummary();
            return SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    _buildSummaryCard(provider, weekly),
                    const SizedBox(height: 12),
                    _buildTransactionHeader(),
                    _buildTransactionList(provider),
                    const SizedBox(height: 120), // space untuk FAB
                  ],
                ),
              ),
            );
          },
        ),

        //  FOOTER CUSTOM
        bottomNavigationBar: AppFooter(
          onHomeTap: () {
            Navigator.pushReplacementNamed(context, '/dashboard');
          },
        ),

        // FLOATING BUTTONS (MIC + ADD)
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: const SizedBox.shrink(),
        persistentFooterButtons: [
          Padding(
            padding: const EdgeInsets.only(left: 6.0, bottom: 6),
            child: AnimatedBuilder(
              animation: _fabAnimation,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, _fabAnimation.value),
                child: child,
              ),
              child: FloatingActionButton(
                heroTag: "mic",
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Voice AI (placeholder)')),
                ),
                backgroundColor: Colors.white,
                elevation: 8,
                child: const Icon(Icons.mic, color: Colors.black87),
              ),
            ),
          ),
          const SizedBox(width: 180),
          Padding(
            padding: const EdgeInsets.only(right: 6.0, bottom: 6),
            child: AnimatedBuilder(
              animation: _fabAnimation,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, -_fabAnimation.value),
                child: child,
              ),
              child: FloatingActionButton(
                heroTag: "add",
                onPressed: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  builder: (_) => const TambahTransaksiModal(),
                ),
                backgroundColor: const Color(0xFF2ECC71),
                elevation: 12,
                child: const Icon(Icons.add, size: 30, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // SUMMARY CARD (glass style)
  Widget _buildSummaryCard(TransactionProvider provider, List<Map<String, dynamic>> weekly) {
    final incomeTotal = weekly.fold(0.0, (s, d) => s + (d['income'] as double));
    final expenseTotal = weekly.fold(0.0, (s, d) => s + (d['expense'] as double));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(16),
            height: 240,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white.withOpacity(0.6), Colors.white.withOpacity(0.35)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text("Saldo", style: GoogleFonts.poppins(color: Colors.grey.shade700)),
                      const SizedBox(height: 6),
                      Text(
                        "Rp ${provider.balance.toStringAsFixed(0)}",
                        style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                    ]),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text("Income (7d)", style: GoogleFonts.poppins(color: Colors.grey.shade700)),
                      const SizedBox(height: 6),
                      Text("Rp ${incomeTotal.toStringAsFixed(0)}", style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.green)),
                      const SizedBox(height: 6),
                      Text("Expense (7d): Rp ${expenseTotal.toStringAsFixed(0)}", style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: Colors.redAccent)),
                    ]),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(show: false),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              getTitlesWidget: (v, meta) {
                                final idx = v.toInt();
                                if (idx < 0 || idx >= weekly.length) return const SizedBox.shrink();
                                final d = weekly[idx]['date'] as DateTime;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6.0),
                                  child: Text("${d.day}", style: GoogleFonts.poppins(fontSize: 12)),
                                );
                              },
                              interval: 1,
                            ),
                          ),
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: List.generate(weekly.length, (i) => FlSpot(i.toDouble(), (weekly[i]['income'] as double) / 1000)),
                            isCurved: true,
                            barWidth: 3,
                            dotData: FlDotData(show: false),
                            color: Colors.green,
                          ),
                          LineChartBarData(
                            spots: List.generate(weekly.length, (i) => FlSpot(i.toDouble(), (weekly[i]['expense'] as double) / 1000)),
                            isCurved: true,
                            barWidth: 3,
                            dotData: FlDotData(show: false),
                            color: Colors.redAccent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text("Daftar Transaksi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildTransactionList(TransactionProvider provider) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.transactions.length,
      itemBuilder: (context, i) {
        final trx = provider.transactions[i];
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailTransaksiPage(id: trx.id))),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: trx.type == 'income' ? Colors.green.shade50 : Colors.red.shade50,
                  child: Icon(trx.type == 'income' ? Icons.arrow_downward : Icons.arrow_upward, color: Colors.black54),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trx.category, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(trx.description, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    ],
                  ),
                ),
                Text(
                  "${trx.type == 'income' ? '+' : '-'} Rp${trx.amount.toStringAsFixed(0)}",
                  style: TextStyle(fontWeight: FontWeight.bold, color: trx.type == 'income' ? Colors.green : Colors.red),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
