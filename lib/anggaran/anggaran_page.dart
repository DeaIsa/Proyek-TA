import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:genzfin/components/app_header2.dart';
import 'package:genzfin/components/app_footer2.dart';
import 'package:genzfin/anggaran/providers/anggaran_provider.dart';
import 'widgets/kategori_induk_card.dart';
import 'tambah_subkategori.dart';
import 'package:genzfin/currency_formatter.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class AnggaranPage extends StatelessWidget {
  const AnggaranPage({super.key});

  @override
  Widget build(BuildContext context) {
    final anggaranProv = Provider.of<AnggaranProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Modern very light gray background

      // HEADER
      appBar: const AppHeader(title: "Anggaran"),

      // FOOTER
      bottomNavigationBar: AppFooter(
        onHomeTap: () {
          Navigator.pushReplacementNamed(context, '/dashboard');
        },
      ),

      // FLOATING BUTTON
      floatingActionButton: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
          borderRadius: BorderRadius.circular(20),
        ),
        child: FloatingActionButton(
          backgroundColor: const Color(0xFF10B981),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          onPressed: () {
            if (anggaranProv.anggaranList.isEmpty) return;

            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const TambahSubKategoriModal(),
            );
          },
          child: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 32,
          ),
        ),
      ),

      // BODY
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // JUDUL & FILTER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      "Anggaran Bulanan",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded, 
                          color: Color(0xFF10B981), 
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: anggaranProv.selectedMonth,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF94A3B8)),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                            isDense: true,
                            items: anggaranProv.monthList
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                anggaranProv.changeMonth(value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(width: 1, height: 16, color: const Color(0xFFE2E8F0)),
                        const SizedBox(width: 8),
                        DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: anggaranProv.selectedYear,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF94A3B8)),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                            isDense: true,
                            items: anggaranProv.yearList
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e.toString()),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                anggaranProv.changeYear(value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // RINGKASAN ANGGARAN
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
                    const SizedBox(height: 12),

                    CircularPercentIndicator(
                      radius: 90,
                      lineWidth: 16,
                      percent: anggaranProv.progress.clamp(0.0, 1.0),
                      circularStrokeCap: CircularStrokeCap.round,
                      progressColor: const Color(0xFF10B981),
                      backgroundColor: const Color(0xFFF1F5F9),
                      center: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "${(anggaranProv.progress * 100).toStringAsFixed(0)}%",
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatRupiah(anggaranProv.sisaAnggaran),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    const Divider(color: Color(0xFFF1F5F9), thickness: 1.5),
                    const SizedBox(height: 16),
                    _buildCalcRow("Total Limit Awal", anggaranProv.totalLimitAwal, isPositive: true),
                    const SizedBox(height: 8),
                    _buildCalcRow("Total Dana Tambahan", anggaranProv.totalDanaTambahan, isPositive: true),
                    const SizedBox(height: 8),
                    _buildCalcRow("Total Terpakai", anggaranProv.totalTerpakai, isNegative: true),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // PRIMER
              KategoriIndukCard(
                title: "Primer",
                kategori: anggaranProv.primerSubkategori,
                sisa: anggaranProv.sisaAnggaranPrimer,
              ),

              // SEKUNDER
              KategoriIndukCard(
                title: "Sekunder",
                kategori: anggaranProv.sekunderSubkategori,
                sisa: anggaranProv.sisaAnggaranSekunder,
              ),

              const SizedBox(height: 8),

              // RIWAYAT
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, "/riwayatAnggaran");
                  },
                  icon: const Icon(Icons.history_rounded, size: 20, color: Color(0xFF10B981)),
                  label: const Text(
                    "Riwayat Anggaran Bulan Sebelumnya",
                    style: TextStyle(
                      color: Color(0xFF10B981),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalcRow(String label, int value, {bool isPositive = false, bool isNegative = false}) {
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
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
          ),
        ),
        Text(
          "$prefix${formatRupiah(value)}",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valColor,
          ),
        ),
      ],
    );
  }
}