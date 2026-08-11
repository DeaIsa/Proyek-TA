import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import 'package:genzfin/components/app_header2.dart';
import 'package:genzfin/components/app_footer2.dart';
import 'package:genzfin/anggaran/providers/anggaran_provider.dart';
import 'package:genzfin/tabungan/providers/tabungan_provider.dart';
import 'widgets/kategori_induk_card.dart';
import 'tambah_subkategori.dart';
import 'package:genzfin/currency_formatter.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:genzfin/transaksi/providers/transaksi_provider.dart';
import 'package:genzfin/anggaran/services/anggaran_service.dart';

class AnggaranPage extends StatelessWidget {
  const AnggaranPage({super.key});

  @override
  Widget build(BuildContext context) {
    final anggaranProv = Provider.of<AnggaranProvider>(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!anggaranProv.hasShownExpiredNotification && !anggaranProv.isLoading) {
        bool hasExpired = false;
        String? expiredName;
        final allCategories = [...anggaranProv.primerSubkategori, ...anggaranProv.sekunderSubkategori];
        for (var cat in allCategories) {
          final pAkhir = cat['periode_akhir'];
          if (pAkhir != null) {
            final akhir = DateTime.tryParse(pAkhir);
            if (akhir != null && DateTime.now().isAfter(akhir)) {
              hasExpired = true;
              expiredName = cat['nama_kategori'];
              break;
            }
          }
        }
        if (hasExpired) {
          anggaranProv.hasShownExpiredNotification = true;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Periode anggaran "$expiredName" telah berakhir.'),
              backgroundColor: const Color(0xFFF59E0B),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    });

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
            if (anggaranProv.anggaranList.isEmpty && anggaranProv.filteredAnggaran.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Belum ada alokasi anggaran. Silakan buat alokasi terlebih dahulu."),
                  backgroundColor: Color(0xFFF59E0B),
                ),
              );
              return;
            }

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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Anggaran",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: anggaranProv.isCurrentPeriode
                                ? const Color(0xFFECFDF5)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: anggaranProv.isCurrentPeriode
                                  ? const Color(0xFFA7F3D0)
                                  : const Color(0xFFCBD5E1),
                            ),
                          ),
                          child: Text(
                            anggaranProv.statusPeriode,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: anggaranProv.isCurrentPeriode
                                  ? const Color(0xFF059669)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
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

              // KARTU HISTORI SISA PERIODE BERAKHIR (MULTI-PERIODE PADA PERIODE AKTIF)
              if (anggaranProv.unprocessedSisaList.isNotEmpty) ...[
                const SizedBox(height: 16),
                for (var sisaItem in anggaranProv.unprocessedSisaList) ...[
                  _buildPeriodeBerakhirCard(
                    context: context,
                    anggaranProv: anggaranProv,
                    namaBulan: sisaItem['nama_bulan']?.toString() ?? '',
                    bulan: (sisaItem['bulan'] as num?)?.toInt() ?? 1,
                    tahun: (sisaItem['tahun'] as num?)?.toInt() ?? DateTime.now().year,
                    sisaNominal: (sisaItem['sisa'] as num?)?.toInt() ?? 0,
                    statusInfo: sisaItem['status_info'] as Map<String, dynamic>? ?? {'status': 'belum', 'text': 'Belum diproses', 'is_processed': false},
                    showAlokasikanButton: true,
                  ),
                  const SizedBox(height: 12),
                ],
              ],

              // KARTU DANA TAMBAHAN ROLLOVER (BELUM DIALOKASIKAN KE KATEGORI)
              if (anggaranProv.hasUnallocatedRollover) ...[
                const SizedBox(height: 16),
                for (var rolloverItem in anggaranProv.unallocatedRolloverList) ...[
                  _buildDanaTambahanRolloverCard(
                    context: context,
                    anggaranProv: anggaranProv,
                    item: rolloverItem,
                  ),
                  const SizedBox(height: 12),
                ],
              ],

              // STATUS PERIODE (KARTU HIJAU PERIODE BERAKHIR PADA MODE HISTORI)
              if (!anggaranProv.isCurrentPeriode) ...[
                const SizedBox(height: 16),
                _buildPeriodeBerakhirCard(
                  context: context,
                  anggaranProv: anggaranProv,
                  namaBulan: anggaranProv.selectedMonth,
                  bulan: anggaranProv.selectedMonthIndex,
                  tahun: anggaranProv.selectedYear,
                  sisaNominal: anggaranProv.sisaAnggaran,
                  statusInfo: anggaranProv.currentPeriodeStatusInfo,
                  showAlokasikanButton: !(anggaranProv.currentPeriodeStatusInfo['is_processed'] == true),
                ),
              ],

              const SizedBox(height: 24),

              // EMPTY STATE JIKA TIDAK ADA DATA PADA PERIODE TERPILIH (DAN TIDAK ADA DANA ROLLOVER)
              if (anggaranProv.filteredAnggaran.isEmpty && anggaranProv.danaRolloverPeriode == 0) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.folder_open_rounded,
                          size: 40,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Alokasi ${anggaranProv.selectedMonth} ${anggaranProv.selectedYear} belum dibuat",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Belum ada alokasi anggaran pada bulan ini",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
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
                            const Text(
                              "Sisa Anggaran",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatRupiah(anggaranProv.sisaAnggaran),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "${anggaranProv.selectedMonth} ${anggaranProv.selectedYear}",
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF94A3B8),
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
                      if (anggaranProv.incomingRolloverList.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        for (var rx in anggaranProv.incomingRolloverList) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFA7F3D0)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline_rounded, size: 14, color: Color(0xFF059669)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    "Dana tambahan rollover ${formatRupiah((rx['nominal'] as num?)?.toInt() ?? 0)} (${rx['judul_transaksi'] ?? 'Rollover'})",
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF065F46),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: 8),
                      _buildCalcRow("Total Terpakai", anggaranProv.totalTerpakai, isNegative: true),
                      const SizedBox(height: 8),
                      _buildCalcRow(
                        "Sisa Periode ${anggaranProv.selectedMonth} ${anggaranProv.selectedYear}",
                        anggaranProv.sisaAnggaran,
                        isPositive: true,
                        isBold: true,
                        showPrefix: false,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // JIKA MEMILIKI ANGGARAN TETAPI BELUM ADA SUBKATEGORI PADA PERIODE INI
                if (anggaranProv.primerSubkategori.isEmpty && anggaranProv.sekunderSubkategori.isEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: const BoxDecoration(
                            color: Color(0xFFECFDF5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF10B981),
                            size: 38,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Alokasi ${anggaranProv.selectedMonth} ${anggaranProv.selectedYear} berhasil dibuat",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Belum ada kategori anggaran pada periode ini",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (ctx) => const TambahSubKategoriModal(),
                            );
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text(
                            "Tambah Kategori",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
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
                ],
              ],

              const SizedBox(height: 8),

              // RIWAYAT
              Center(
                child: TextButton.icon(
                  onPressed: () async {
                    final currMonth = anggaranProv.selectedMonth;
                    final currYear = anggaranProv.selectedYear;
                    await anggaranProv.loadRiwayatPeriode(currMonth, currYear);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Menampilkan riwayat anggaran periode $currMonth $currYear"),
                          duration: const Duration(seconds: 2),
                          backgroundColor: const Color(0xFF10B981),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.history_rounded, size: 20, color: Color(0xFF10B981)),
                  label: Text(
                    "Lihat Riwayat ${anggaranProv.selectedMonth} ${anggaranProv.selectedYear}",
                    style: const TextStyle(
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

  // ==============================================================
  // KARTU INFORMASI PERIODE BERAKHIR DENGAN STATUS CHIP & TEMA HIJAU
  // ==============================================================
  Widget _buildPeriodeBerakhirCard({
    required BuildContext context,
    required AnggaranProvider anggaranProv,
    required String namaBulan,
    required int bulan,
    required int tahun,
    required int sisaNominal,
    required Map<String, dynamic> statusInfo,
    required bool showAlokasikanButton,
  }) {
    final isProcessed = statusInfo['is_processed'] == true;
    final statusText = statusInfo['text']?.toString() ?? (isProcessed ? 'Sudah diproses' : 'Belum diproses');
    final statusType = statusInfo['status']?.toString() ?? (isProcessed ? 'tabungan' : 'belum');

    Color chipBg;
    Color chipBorder;
    Color chipText;
    IconData chipIcon;

    if (isProcessed) {
      chipBg = const Color(0xFFD1FAE5);
      chipBorder = const Color(0xFF6EE7B7);
      chipText = const Color(0xFF065F46);
      chipIcon = statusType == 'tabungan' ? Icons.savings_outlined : Icons.swap_horiz_rounded;
    } else {
      chipBg = const Color(0xFFF1F5F9);
      chipBorder = const Color(0xFFCBD5E1);
      chipText = const Color(0xFF64748B);
      chipIcon = Icons.access_time_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFA7F3D0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFD1FAE5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.event_available_rounded,
                  color: Color(0xFF10B981),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF6EE7B7)),
                      ),
                      child: const Text(
                        "Periode Berakhir",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF065F46),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Periode $namaBulan $tahun telah berakhir",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
                        children: [
                          TextSpan(text: "Sisa dana $namaBulan $tahun: "),
                          TextSpan(
                            text: formatRupiah(sisaNominal),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFA7F3D0), height: 1, thickness: 0.8),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: chipBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(chipIcon, size: 13, color: chipText),
                    const SizedBox(width: 5),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: chipText,
                      ),
                    ),
                  ],
                ),
              ),
              if (showAlokasikanButton && !isProcessed && sisaNominal > 0)
                ElevatedButton(
                  onPressed: () {
                    _showRolloverDialogItem(
                      context: context,
                      provider: anggaranProv,
                      namaBulan: namaBulan,
                      bulan: bulan,
                      tahun: tahun,
                      sisaNominal: sisaNominal,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Alokasikan",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showRolloverDialogItem({
    required BuildContext context,
    required AnggaranProvider provider,
    required String namaBulan,
    required int bulan,
    required int tahun,
    required int sisaNominal,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        int targetBulanIndex = bulan == 12 ? 1 : bulan + 1;
        int targetTahun = bulan == 12 ? tahun + 1 : tahun;
        String targetBulan = provider.monthList[targetBulanIndex - 1];

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: 24 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Pilihan Alokasi Sisa Anggaran",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Sisa anggaran periode $namaBulan $tahun sebesar ${formatRupiah(sisaNominal)} dapat dialokasikan:",
                    style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 20),

                  // Opsi 1: Pindahkan ke Tabungan
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.savings_rounded, color: Color(0xFF10B981)),
                    ),
                    title: const Text(
                      "Pindahkan ke Tabungan",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                    ),
                    subtitle: const Text(
                      "Tambahkan sisa dana ke tabungan",
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                    onTap: () async {
                      final tabunganProv = Provider.of<TabunganProvider>(context, listen: false);
                      await tabunganProv.fetchTabungan();

                      if (!context.mounted) return;

                      final listTabungan = tabunganProv.tabunganList;

                      // 1. Jika daftar kosong
                      if (listTabungan.isEmpty) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Silakan buat tabungan terlebih dahulu."),
                            backgroundColor: Color(0xFFEF4444),
                          ),
                        );
                        return;
                      }

                      // 2. Tampilkan dialog pilihan tabungan
                      Navigator.pop(ctx);
                      _showPilihTabunganModalItem(
                        context: context,
                        anggaranProv: provider,
                        tabunganProv: tabunganProv,
                        listTabungan: listTabungan,
                        namaBulan: namaBulan,
                        bulan: bulan,
                        tahun: tahun,
                        sisaNominal: sisaNominal,
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Opsi 2: Bawa ke Anggaran Periode Ini
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.add_chart_rounded, color: Color(0xFF3B82F6)),
                    ),
                    title: const Text(
                      "Pindahkan ke Anggaran ",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                    ),
                    subtitle: Text(
                      "Gunakan sebagai dana tambahan menuju anggaran periode $targetBulan $targetTahun",
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: Color(0xFF94A3B8)),
                    onTap: () async {
                      Navigator.pop(ctx);

                      List<Map<String, dynamic>> listAnggaran = [];
                      try {
                        final service = AnggaranService();
                        listAnggaran = await service.getSubkategoriTersediaUntukAlokasi(
                          month: targetBulanIndex,
                          year: targetTahun,
                        );
                      } catch (_) {}

                      if (listAnggaran.isEmpty) {
                        listAnggaran = [
                          ...provider.primerSubkategori,
                          ...provider.sekunderSubkategori
                        ].map((e) => Map<String, dynamic>.from(e as Map)).toList();
                      }

                      if (listAnggaran.isEmpty) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Belum ada kategori/subkategori aktif di periode tujuan."),
                              backgroundColor: Color(0xFFEF4444),
                            ),
                          );
                        }
                        return;
                      }

                      if (context.mounted) {
                        _showPilihAnggaranModalItem(
                          context: context,
                          provider: provider,
                          listAnggaran: listAnggaran,
                          namaBulan: namaBulan,
                          bulan: bulan,
                          tahun: tahun,
                          sisaNominal: sisaNominal,
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 14),

                  // Opsi 3: Nanti Saja (Tutup modal tanpa perubahan)
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        "Nanti Saja",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showPilihAnggaranModalItem({
    required BuildContext context,
    required AnggaranProvider provider,
    required List<dynamic> listAnggaran,
    required String namaBulan,
    required int bulan,
    required int tahun,
    required int sisaNominal,
  }) {
    int targetBulanIndex = bulan == 12 ? 1 : bulan + 1;
    int targetTahun = bulan == 12 ? tahun + 1 : tahun;
    String targetBulan = provider.monthList[targetBulanIndex - 1];

    final Map<String, int> nominalInputMap = {};
    for (var item in listAnggaran) {
      final String id = item['id']?.toString() ?? '';
      if (id.isNotEmpty) {
        nominalInputMap[id] = 0;
      }
    }

    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (pilihCtx) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            final int totalInput = nominalInputMap.values.fold(0, (sum, v) => sum + v);
            final int selisih = sisaNominal - totalInput;
            final bool isValid = (totalInput == sisaNominal) && !nominalInputMap.values.any((v) => v < 0);

            return SafeArea(
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(pilihCtx).size.height * 0.85,
                ),
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 20,
                  bottom: 20 + MediaQuery.of(pilihCtx).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Alokasi Sisa Anggaran",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(pilihCtx),
                          icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                    Text(
                      "Atur pembagian sisa dana $namaBulan $tahun sebesar ${formatRupiah(sisaNominal)} ke subkategori periode $targetBulan $targetTahun:",
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 14),

                    // Ringkasan Info Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Sisa Dana Dipindahkan:", style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              Text(formatRupiah(sisaNominal), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Total Diinput:", style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              Text(formatRupiah(totalInput), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                            ],
                          ),
                          const Divider(height: 12, thickness: 0.8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("Belum Dialokasikan:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                              Text(
                                formatRupiah(selisih),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: selisih == 0 ? const Color(0xFF10B981) : (selisih > 0 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Validation Banner
                    if (totalInput < sisaNominal) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Text(
                          "Total alokasi kurang ${formatRupiah(sisaNominal - totalInput)}. Wajib tepat ${formatRupiah(sisaNominal)}.",
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFD97706)),
                        ),
                      ),
                    ] else if (totalInput > sisaNominal) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFCA5A5)),
                        ),
                        child: Text(
                          "Total alokasi melebihi sisa sebesar ${formatRupiah(totalInput - sisaNominal)}.",
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFDC2626)),
                        ),
                      ),
                    ] else ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: const Text(
                          "Total alokasi pas! Siap disimpan.",
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF059669)),
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // List of Subcategories
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: listAnggaran.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = listAnggaran[index];
                          final String id = item['id'].toString();
                          final String nama = item['nama_kategori']?.toString() ?? 'Kategori';
                          final String jenis = (item['jenis_kategori']?.toString() ?? '').toUpperCase();
                          final int currentLimit = (item['nominal_dialokasikan'] as num?)?.toInt() ?? 0;

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        nama,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        jenis,
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Alokasi saat ini: ${formatRupiah(currentLimit)}",
                                  style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    isDense: true,
                                    prefixText: "Rp ",
                                    hintText: "0",
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                                    ),
                                  ),
                                  onChanged: (val) {
                                    final cleanVal = val.replaceAll(RegExp(r'[^0-9]'), '');
                                    final int parsed = int.tryParse(cleanVal) ?? 0;
                                    setStateModal(() {
                                      nominalInputMap[id] = parsed;
                                    });
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: (isValid && !isSubmitting)
                            ? () async {
                                setStateModal(() {
                                  isSubmitting = true;
                                });

                                final List<Map<String, dynamic>> typedSubList = listAnggaran
                                    .map((e) => Map<String, dynamic>.from(e as Map))
                                    .toList();

                                final ok = await provider.prosesRolloverMultiSubkategoriKeAnggaran(
                                  namaBulan: namaBulan,
                                  bulan: bulan,
                                  tahun: tahun,
                                  totalSisaNominal: sisaNominal,
                                  alokasiNominalMap: nominalInputMap,
                                  subkategoriList: typedSubList,
                                );

                                if (context.mounted) {
                                  Navigator.pop(pilihCtx);

                                  if (ok) {
                                    try {
                                      final transProv = Provider.of<TransaksiProvider>(context, listen: false);
                                      await transProv.getTransaksi();
                                    } catch (_) {}

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text("Berhasil mengalokasikan sisa dana $namaBulan $tahun sebesar ${formatRupiah(sisaNominal)} ke anggaran $targetBulan $targetTahun"),
                                        backgroundColor: const Color(0xFF10B981),
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Gagal memproses alokasi rollover anggaran."),
                                        backgroundColor: Color(0xFFEF4444),
                                      ),
                                    );
                                  }
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          disabledBackgroundColor: const Color(0xFFCBD5E1),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text(
                                "Simpan Alokasi",
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showPilihTabunganModalItem({
    required BuildContext context,
    required AnggaranProvider anggaranProv,
    required TabunganProvider tabunganProv,
    required List<dynamic> listTabungan,
    required String namaBulan,
    required int bulan,
    required int tahun,
    required int sisaNominal,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (pilihCtx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: 24 + MediaQuery.of(pilihCtx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Pilih Rekening Tabungan",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(pilihCtx),
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "Pilih tabungan tujuan untuk memindahkan sisa dana $namaBulan $tahun sebesar ${formatRupiah(sisaNominal)}:",
                  style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: listTabungan.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = listTabungan[index];
                      final String id = item is Map ? item['id'].toString() : (item as dynamic).id.toString();
                      final String nama = item is Map ? (item['nama_tabungan']?.toString() ?? 'Tabungan') : (item as dynamic).namaTabungan.toString();
                      final int saldo = item is Map ? ((item['saldo'] as num?)?.toInt() ?? 0) : ((item as dynamic).saldo as int? ?? 0);

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.savings_rounded, color: Color(0xFF10B981)),
                        ),
                        title: Text(
                          nama,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                        ),
                        subtitle: Text(
                          "Saldo: ${formatRupiah(saldo)}",
                          style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF94A3B8)),
                        onTap: () async {
                          Navigator.pop(pilihCtx);
                          await _eksekusiPindahkanKeTabunganItem(
                            context: context,
                            anggaranProv: anggaranProv,
                            tabunganProv: tabunganProv,
                            targetTabunganId: id,
                            targetNama: nama,
                            namaBulan: namaBulan,
                            bulan: bulan,
                            tahun: tahun,
                            nominal: sisaNominal,
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _eksekusiPindahkanKeTabunganItem({
    required BuildContext context,
    required AnggaranProvider anggaranProv,
    required TabunganProvider tabunganProv,
    required String targetTabunganId,
    required String targetNama,
    required String namaBulan,
    required int bulan,
    required int tahun,
    required int nominal,
  }) async {
    final ok = await anggaranProv.prosesRolloverItemKeTabungan(
      namaBulan: namaBulan,
      bulan: bulan,
      tahun: tahun,
      nominal: nominal,
      tabunganId: targetTabunganId,
    );

    if (ok) {
      await tabunganProv.fetchTabungan();
      await anggaranProv.loadAnggaranByPeriode(
        anggaranProv.selectedMonthIndex,
        anggaranProv.selectedYear,
      );

      try {
        final transProv = Provider.of<TransaksiProvider>(context, listen: false);
        await transProv.getTransaksi();
      } catch (_) {}

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Berhasil memindahkan sisa dana $namaBulan $tahun ke Tabungan $targetNama"),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Gagal memindahkan sisa anggaran ke tabungan."),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  Widget _buildCalcRow(
    String label,
    int value, {
    bool isPositive = false,
    bool isNegative = false,
    bool isBold = false,
    bool showPrefix = true,
  }) {
    Color valColor = const Color(0xFF1E293B);
    String prefix = "";
    if (isPositive) {
      if (showPrefix) prefix = "+ ";
      valColor = const Color(0xFF10B981);
    } else if (isNegative) {
      if (showPrefix) prefix = "- ";
      valColor = const Color(0xFFEF4444);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: isBold ? const Color(0xFF1E293B) : const Color(0xFF64748B),
          ),
        ),
        Text(
          "$prefix${formatRupiah(value)}",
          style: TextStyle(
            fontSize: isBold ? 15 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valColor,
          ),
        ),
      ],
    );
  }

  // ==============================================================
  // KARTU DANA TAMBAHAN ROLLOVER (BELUM DIALOKASIKAN KE KATEGORI)
  // ==============================================================
  Widget _buildDanaTambahanRolloverCard({
    required BuildContext context,
    required AnggaranProvider anggaranProv,
    required Map<String, dynamic> item,
  }) {
    final int nominal = (item['nominal'] as num?)?.toInt() ?? 0;
    final String judul = item['judul_transaksi']?.toString() ?? 'Rollover';
    final String sumberPeriode = judul.replaceAll('Rollover ', '').trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFA7F3D0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Color(0xFFD1FAE5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: Color(0xFF059669),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.hourglass_empty_rounded, size: 12, color: Color(0xFFD97706)),
                          SizedBox(width: 4),
                          Text(
                            "Belum dialokasikan ke kategori",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD97706),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Dana Tambahan dari $sumberPeriode +${formatRupiah(nominal)}",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Dana rollover ini siap dibagi ke subkategori anggaran periode ${anggaranProv.selectedMonth} ${anggaranProv.selectedYear}.",
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                _showAturDanaTambahanModal(
                  context: context,
                  anggaranProv: anggaranProv,
                  rolloverItem: item,
                );
              },
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: const Text(
                "Atur Dana Tambahan",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // MODAL BOTTOM SHEET ATUR DANA TAMBAHAN ROLLOVER KE SUBKATEGORI
  // ==============================================================
  void _showAturDanaTambahanModal({
    required BuildContext context,
    required AnggaranProvider anggaranProv,
    required Map<String, dynamic> rolloverItem,
  }) async {
    final int availableRollover = (rolloverItem['nominal'] as num?)?.toInt() ?? 0;
    final String judul = rolloverItem['judul_transaksi']?.toString() ?? 'Rollover';
    final String sumberPeriode = judul.replaceAll('Rollover ', '').trim();

    // Ambil daftar subkategori yang tersedia
    final subkategoriList = await anggaranProv.getSubkategoriTersediaUntukAlokasi();

    if (!context.mounted) return;

    final Map<String, TextEditingController> controllers = {};
    final Map<String, int> allocationMap = {};

    for (var sub in subkategoriList) {
      final String nama = sub['nama_kategori']?.toString() ?? '';
      final String jenis = (sub['jenis_kategori']?.toString() ?? 'primer').toLowerCase();
      final String key = '$jenis:$nama'.toLowerCase();
      controllers[key] = TextEditingController();
      allocationMap[key] = 0;
    }

    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final int totalAllocated = allocationMap.values.fold(0, (sum, val) => sum + (val > 0 ? val : 0));
            final int sisaBelumDibagi = availableRollover - totalAllocated;
            final bool isOverLimit = totalAllocated > availableRollover;

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 24,
                  right: 24,
                  top: 24,
                  bottom: 24 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // HEADER MODAL
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Atur Dana Tambahan",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Bagi dana rollover $sumberPeriode ke subkategori",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(modalCtx),
                            icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // BANNER DANA ROLLOVER
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: Color(0xFFD1FAE5),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet_rounded,
                                color: Color(0xFF059669),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Dana Rollover Tersedia",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF065F46),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    formatRupiah(availableRollover),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF065F46),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // LIVE INDICATOR BOXES
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isOverLimit ? const Color(0xFFFCA5A5) : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Total Dialokasikan",
                                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatRupiah(totalAllocated),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isOverLimit ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "Sisa Belum Dibagi",
                                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatRupiah(sisaBelumDibagi < 0 ? 0 : sisaBelumDibagi),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isOverLimit ? const Color(0xFFEF4444) : const Color(0xFF334155),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (isOverLimit) ...[
                        const SizedBox(height: 8),
                        const Row(
                          children: [
                            Icon(Icons.error_outline_rounded, size: 14, color: Color(0xFFEF4444)),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                "Total pembagian tidak boleh melebihi dana rollover!",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFEF4444),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 16),
                      const Text(
                        "Pilih & Masukkan Nominal Subkategori:",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 8),

                      if (subkategoriList.isEmpty) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF1F5F9),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.info_outline_rounded,
                                  size: 32,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "Tambahkan kategori anggaran ${anggaranProv.selectedMonth} terlebih dahulu sebelum mengatur dana tambahan.",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        for (var sub in subkategoriList) ...[
                          Builder(builder: (context) {
                            final String nama = sub['nama_kategori']?.toString() ?? '';
                            final String jenis = (sub['jenis_kategori']?.toString() ?? 'primer').toLowerCase();
                            final String key = '$jenis:$nama'.toLowerCase();
                            final int currentLimit = (sub['nominal_dialokasikan'] as num?)?.toInt() ?? 0;
                            final isPrimer = jenis == 'primer';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isPrimer ? const Color(0xFFE0E7FF) : const Color(0xFFFEF3C7),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          isPrimer ? "Primer" : "Sekunder",
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: isPrimer ? const Color(0xFF4338CA) : const Color(0xFFB45309),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          nama,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "Limit: ${formatRupiah(currentLimit)}",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF475569),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: controllers[key],
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            hintText: "0",
                                            prefixText: "Rp ",
                                            prefixStyle: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1E293B),
                                            ),
                                            isDense: true,
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(10),
                                              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(10),
                                              borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                                            ),
                                          ),
                                          onChanged: (val) {
                                            final cleanStr = val.replaceAll(RegExp(r'[^0-9]'), '');
                                            final parsed = int.tryParse(cleanStr) ?? 0;
                                            setModalState(() {
                                              allocationMap[key] = parsed;
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      TextButton(
                                        onPressed: () {
                                          final currentVal = allocationMap[key] ?? 0;
                                          final int maxCanAdd = math.max(0, availableRollover - (totalAllocated - currentVal));
                                          controllers[key]?.text = maxCanAdd.toString();
                                          setModalState(() {
                                            allocationMap[key] = maxCanAdd;
                                          });
                                        },
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                          backgroundColor: const Color(0xFFECFDF5),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: const Text(
                                          "+Semua Sisa",
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF059669),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ],

                      const SizedBox(height: 16),

                      // ACTION BUTTONS
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(modalCtx),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                side: const BorderSide(color: Color(0xFFCBD5E1)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                "Batal",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: (subkategoriList.isEmpty || totalAllocated <= 0 || isOverLimit || isSubmitting)
                                  ? null
                                  : () async {
                                      setModalState(() => isSubmitting = true);

                                      final ok = await anggaranProv.alokasikanDanaRollover(
                                        alokasiNominalMap: allocationMap,
                                        subkategoriList: subkategoriList,
                                      );

                                      setModalState(() => isSubmitting = false);

                                      if (ok && modalCtx.mounted) {
                                        Navigator.pop(modalCtx);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text("Dana rollover berhasil dialokasikan ke subkategori!"),
                                              backgroundColor: Color(0xFF10B981),
                                            ),
                                          );
                                        }
                                      } else {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text("Gagal mengalokasikan dana rollover."),
                                              backgroundColor: Color(0xFFEF4444),
                                            ),
                                          );
                                        }
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                disabledBackgroundColor: const Color(0xFFCBD5E1),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: isSubmitting
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      "Simpan Alokasi",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}