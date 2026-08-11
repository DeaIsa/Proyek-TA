import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/anggaran_model.dart';
import '../services/anggaran_service.dart';

class AnggaranProvider with ChangeNotifier {
  final AnggaranService _service = AnggaranService();

  AnggaranProvider() {
    selectedMonth = monthList[DateTime.now().month - 1];
    selectedYear = DateTime.now().year;
    _initProvider();
  }

  Future<void> _initProvider() async {
    try {
      anggaranList = await _service.getAnggaran();
    } catch (_) {}
    await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);
  }

  List<AnggaranModel> anggaranList = [];
  List<AnggaranModel> filteredAnggaran = [];

  bool isLoading = false;
  bool hasShownExpiredNotification = false;

  // Multi-period unprocessed sisa & status tracking
  List<Map<String, dynamic>> unprocessedSisaList = [];
  Map<String, dynamic> currentPeriodeStatusInfo = {};
  List<Map<String, dynamic>> incomingRolloverList = [];
  List<Map<String, dynamic>> unallocatedRolloverList = [];

  // Sisa periode sebelumnya untuk fitur rollover
  int sisaBulanLalu = 0;
  int danaRolloverPeriode = 0;

  // SUMMARY MAKRO
  int totalAnggaran = 0;
  int totalTerpakai = 0;
  int sisaAnggaran = 0;

  // LIMIT AWAL (Dari alokasi_keuangan)
  int limitAwalPrimer = 0;
  int limitAwalSekunder = 0;

  // TOTAL ANGGARAN (Limit Awal + Dana Tambahan)
  int totalAnggaranPrimer = 0;
  int totalAnggaranSekunder = 0;

  int get totalUnallocatedRollover => unallocatedRolloverList.fold(
        0,
        (sum, item) => sum + ((item['nominal'] as num?)?.toInt() ?? 0),
      );

  bool get hasUnallocatedRollover => totalUnallocatedRollover > 0;

  // SISA ANGGARAN (Dihitung dari Total - Terpakai)
  int get sisaAnggaranPrimer {
    final sisa = totalAnggaranPrimer - terpakaiPrimer;
    return sisa < 0 ? 0 : sisa;
  }

  int get sisaAnggaranSekunder {
    final sisa = totalAnggaranSekunder - terpakaiSekunder;
    return sisa < 0 ? 0 : sisa;
  }

  // AGGREGATE DASHBOARD
  int get totalLimitAwal => limitAwalPrimer + limitAwalSekunder;
  int get totalDanaTambahan => danaTambahanPrimer + danaTambahanSekunder + danaRolloverPeriode;

  // DANA TAMBAHAN (Dihitung dari selisih Total - Limit Awal)
  int get danaTambahanPrimer => math.max(0, totalAnggaranPrimer - limitAwalPrimer);
  int get danaTambahanSekunder => math.max(0, totalAnggaranSekunder - limitAwalSekunder);

  // TERPAKAI
  int terpakaiPrimer = 0;
  int terpakaiSekunder = 0;

  // (Legacy fields temporarily kept for backward compatibility if needed)
  int limitPrimer = 0;
  int limitSekunder = 0;
  int terisiPrimer = 0;
  int terisiSekunder = 0;
  
  int get sisaLimitPrimer => limitPrimer - terisiPrimer;
  int get sisaLimitSekunder => limitSekunder - terisiSekunder;

  double get progress {
    if (totalAnggaran == 0) return 0;
    return totalTerpakai / totalAnggaran;
  }

  // FILTER BULAN
  final List<String> monthList = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  // FILTER TAHUN
  final List<int> yearList = [
    2022,
    2023,
    2024,
    2025,
    2026,
    2027,
    2028,
    2029,
    2030,
  ];

  late String selectedMonth;
  late int selectedYear;

  // Helper Periode
  int get selectedMonthIndex => monthList.indexOf(selectedMonth) + 1;

  bool get isCurrentPeriode {
    final now = DateTime.now();
    return selectedMonthIndex == now.month && selectedYear == now.year;
  }

  String get statusPeriode => isCurrentPeriode ? 'Periode Aktif' : 'Riwayat Periode';

  // Helper Periode Sebelumnya
  String get namaBulanSebelumnya {
    int prevMonthIndex = selectedMonthIndex - 1;
    if (prevMonthIndex < 1) prevMonthIndex = 12;
    return monthList[prevMonthIndex - 1];
  }

  int get tahunPeriodeSebelumnya {
    return selectedMonthIndex == 1 ? selectedYear - 1 : selectedYear;
  }

  // ==========================================
  // RESET STATE PERIODE KOSONG
  // ==========================================
  void resetStatePeriode({bool keepRollover = true}) {
    limitAwalPrimer = 0;
    limitAwalSekunder = 0;
    limitPrimer = 0;
    limitSekunder = 0;
    primerSubkategori.clear();
    sekunderSubkategori.clear();
    totalAnggaranPrimer = 0;
    totalAnggaranSekunder = 0;
    terpakaiPrimer = 0;
    terpakaiSekunder = 0;
    terisiPrimer = 0;
    terisiSekunder = 0;
    totalTerpakai = 0;
    if (keepRollover) {
      totalAnggaran = danaRolloverPeriode;
      sisaAnggaran = danaRolloverPeriode;
    } else {
      totalAnggaran = 0;
      sisaAnggaran = 0;
      danaRolloverPeriode = 0;
      incomingRolloverList.clear();
      unallocatedRolloverList.clear();
    }
  }

  // ==========================================
  // LOAD ANGGARAN BERDASARKAN PERIODE (REVISI)
  // ==========================================
  Future<void> loadAnggaranByPeriode(int month, int year) async {
    if (month >= 1 && month <= 12) {
      selectedMonth = monthList[month - 1];
    }
    selectedYear = year;

    isLoading = true;
    notifyListeners();

    try {
      final sw = Stopwatch()..start();

      // Selalu ambil anggaran terbaru untuk menghindari kebocoran state antar user
      anggaranList = await _service.getAnggaran();

      // Pararel fetch anggaran by periode and rollover transactions
      final results = await Future.wait([
        _service.getAnggaranByPeriode(month, year),
        _service.getRolloverTransactionsForPeriod(month: month, year: year),
      ]);
      
      final data = results[0] as List<AnggaranModel>;
      incomingRolloverList = results[1] as List<Map<String, dynamic>>;

      danaRolloverPeriode = incomingRolloverList.fold(0, (sum, t) => sum + ((t['nominal'] as num?)?.toInt() ?? 0));

      final Map<String, AnggaranModel> activeMap = {};
      for (final a in data) {
        final key = a.namaAnggaran.toLowerCase();
        if (!activeMap.containsKey(key)) {
          activeMap[key] = a;
        }
      }
      filteredAnggaran = activeMap.values.toList();

      unallocatedRolloverList = incomingRolloverList
          .where((t) =>
              t['detail_anggaran_id'] == null ||
              t['detail_anggaran_id'].toString().trim().isEmpty)
          .toList();

      if (filteredAnggaran.isEmpty) {
        if (anggaranList.isNotEmpty) {
          resetStatePeriode(keepRollover: true);
        } else {
          resetStatePeriode(keepRollover: true);
        }
      } else {
        await Future.wait([
          _updateLimitAwal(),
          loadSemuakategori(notify: false)
        ]);
        hitungSummary(notify: false);
      }

      if (isCurrentPeriode) {
        final anggaranIds = anggaranList.map((a) => a.id).toList();
        unprocessedSisaList = await _service.getUnprocessedSisaPeriods(
          currentMonth: month,
          currentYear: year,
          anggaranIds: anggaranIds,
        );
        sisaBulanLalu = unprocessedSisaList.isNotEmpty
            ? (unprocessedSisaList.first['sisa'] as int? ?? 0)
            : 0;
        currentPeriodeStatusInfo = {
          'status': 'aktif',
          'text': 'Periode Aktif',
          'is_processed': false,
        };
      } else {
        unprocessedSisaList = [];
        sisaBulanLalu = 0;
        currentPeriodeStatusInfo = await _service.getStatusSisaPeriode(
          namaBulan: selectedMonth,
          bulan: month,
          tahun: year,
        );
      }
      
      sw.stop();
      debugPrint('TOTAL ANGGARAN LOAD: ${sw.elapsedMilliseconds} ms');
    } catch (e) {
      debugPrint("Error loadAnggaranByPeriode: $e");
    } finally {
      isLoading = false;
      hasShownExpiredNotification = false;
      notifyListeners();
    }
  }

  void filterAnggaranByMonth() {
    final tempAnggaran = List<AnggaranModel>.from(anggaranList);
    final Map<String, AnggaranModel> activeAnggaranMap = {};

    for (final a in tempAnggaran) {
      final key = a.namaAnggaran.toLowerCase();
      if (!activeAnggaranMap.containsKey(key)) {
        activeAnggaranMap[key] = a;
      }
    }

    filteredAnggaran = activeAnggaranMap.values.toList();
  }

  Future<void> _updateLimitAwal() async {
    limitAwalPrimer = 0;
    limitAwalSekunder = 0;
    
    if (filteredAnggaran.isEmpty) {
      limitPrimer = 0;
      limitSekunder = 0;
      return;
    }

    Set<String> uniqueAlokasiIds = {};
    for (var a in filteredAnggaran) {
      if (a.alokasiId != null && a.alokasiId!.isNotEmpty) {
        uniqueAlokasiIds.add(a.alokasiId!);
      }
    }

    final futures = uniqueAlokasiIds.map((alId) => _service.getLimitAlokasi(alokasiId: alId));
    final limits = await Future.wait(futures);

    for (var limit in limits) {
      limitAwalPrimer += limit['primer'] ?? 0;
      limitAwalSekunder += limit['sekunder'] ?? 0;
    }

    // Fallback jika alokasiId null pada record anggaran
    if (limitAwalPrimer == 0 && limitAwalSekunder == 0 && filteredAnggaran.isNotEmpty) {
      for (var a in filteredAnggaran) {
        if (a.namaAnggaran.toLowerCase() == 'primer') {
          limitAwalPrimer += a.totalAnggaran;
        } else if (a.namaAnggaran.toLowerCase() == 'sekunder') {
          limitAwalSekunder += a.totalAnggaran;
        }
      }
    }

    limitPrimer = limitAwalPrimer;
    limitSekunder = limitAwalSekunder;
  }

  Future<void> changeMonth(String month) async {
    selectedMonth = month;
    await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);
  }

  Future<void> changeYear(int year) async {
    selectedYear = year;
    await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);
  }

  Future<void> loadRiwayatPeriode(String month, int year) async {
    selectedMonth = month;
    selectedYear = year;
    await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);
  }

  // ==========================================
  // AKSI ROLLOVER ITEM SPESIFIK (MULTI-PERIODE)
  // ==========================================
  Future<bool> prosesRolloverItemKeTabungan({
    required String namaBulan,
    required int bulan,
    required int tahun,
    required int nominal,
    String? tabunganId,
  }) async {
    if (nominal <= 0) return false;

    final success = await _service.rolloverKeTabungan(
      tabunganId: tabunganId,
      nominal: nominal,
      namaBulanLalu: namaBulan,
      tahunLalu: tahun,
    );

    if (success) {
      await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);
    }
    return success;
  }

  Future<bool> prosesRolloverItemKeAnggaran({
    required String namaBulan,
    required int bulan,
    required int tahun,
    required int nominal,
    String? detailAnggaranId,
  }) async {
    if (nominal <= 0) return false;

    // Hitung periode tujuan (bulan berikutnya dari periode sumber)
    int targetBulanIndex = bulan == 12 ? 1 : bulan + 1;
    int targetTahun = bulan == 12 ? tahun + 1 : tahun;
    String targetBulan = monthList[targetBulanIndex - 1];

    final success = await _service.rolloverKeAnggaran(
      targetDetailAnggaranId: detailAnggaranId,
      nominal: nominal,
      namaBulanLalu: namaBulan,
      tahunLalu: tahun,
      namaBulanTujuan: targetBulan,
      tahunTujuan: targetTahun,
    );

    if (success) {
      await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);
    }
    return success;
  }

  Future<bool> prosesRolloverMultiSubkategoriKeAnggaran({
    required String namaBulan,
    required int bulan,
    required int tahun,
    required int totalSisaNominal,
    required Map<String, int> alokasiNominalMap,
    required List<Map<String, dynamic>> subkategoriList,
  }) async {
    if (totalSisaNominal <= 0 || alokasiNominalMap.isEmpty) return false;

    int totalMauDialokasikan = alokasiNominalMap.values.fold(0, (sum, val) => sum + val);
    if (totalMauDialokasikan != totalSisaNominal) return false;

    int targetBulanIndex = bulan == 12 ? 1 : bulan + 1;
    int targetTahun = bulan == 12 ? tahun + 1 : tahun;
    String targetBulan = monthList[targetBulanIndex - 1];

    final success = await _service.rolloverMultiSubkategoriKeAnggaran(
      namaBulanLalu: namaBulan,
      tahunLalu: tahun,
      namaBulanTujuan: targetBulan,
      tahunTujuan: targetTahun,
      alokasiNominalMap: alokasiNominalMap,
      subkategoriList: subkategoriList,
    );

    if (success) {
      await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);
    }
    return success;
  }


  // Legacy wrappers for backward compatibility
  Future<bool> prosesRolloverKeTabungan([String? tabunganId]) async {
    if (sisaBulanLalu <= 0) return false;
    return prosesRolloverItemKeTabungan(
      namaBulan: namaBulanSebelumnya,
      bulan: selectedMonthIndex == 1 ? 12 : selectedMonthIndex - 1,
      tahun: tahunPeriodeSebelumnya,
      nominal: sisaBulanLalu,
      tabunganId: tabunganId,
    );
  }

  Future<bool> prosesRolloverKeAnggaran([String? detailAnggaranId]) async {
    if (sisaBulanLalu <= 0) return false;
    return prosesRolloverItemKeAnggaran(
      namaBulan: namaBulanSebelumnya,
      bulan: selectedMonthIndex == 1 ? 12 : selectedMonthIndex - 1,
      tahun: tahunPeriodeSebelumnya,
      nominal: sisaBulanLalu,
      detailAnggaranId: detailAnggaranId,
    );
  }

  // ==========================================
  // ALOKASI DANA TAMBAHAN ROLLOVER
  // ==========================================
  Future<List<Map<String, dynamic>>> getSubkategoriTersediaUntukAlokasi() async {
    return await _service.getSubkategoriTersediaUntukAlokasi(
      month: selectedMonthIndex,
      year: selectedYear,
    );
  }

  Future<bool> alokasikanDanaRollover({
    required Map<String, int> alokasiNominalMap,
    required List<Map<String, dynamic>> subkategoriList,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final success = await _service.alokasikanDanaRollover(
        month: selectedMonthIndex,
        year: selectedYear,
        alokasiNominalMap: alokasiNominalMap,
        subkategoriList: subkategoriList,
      );

      await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);
      return success;
    } catch (e) {
      debugPrint("Error alokasikanDanaRollover di provider: $e");
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }


  // KATEGORI
  List<Map<String, dynamic>> primerSubkategori = [];
  List<Map<String, dynamic>> sekunderSubkategori = [];

  // FETCH ANGGARAN
  Future<void> fetchAnggaran() async {
    await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);
  }

  // FETCH KATEGORI
  Future<void> fetchKategori(String anggaranId) async {
    try {
      final data = await _service.getKategoriByPeriode(
        anggaranId: anggaranId,
        month: selectedMonthIndex,
        year: selectedYear,
      );

      primerSubkategori = [];
      sekunderSubkategori = [];

      for (var item in data) {
        if (item['jenis_kategori']?.toString().toLowerCase() == 'primer') {
          primerSubkategori.add(item);
        } else {
          sekunderSubkategori.add(item);
        }
      }

      hitungSummary();

      notifyListeners();
    } catch (e) {
      debugPrint("Error fetchKategori: $e");
    }
  }

  Future<void> loadSemuakategori({bool notify = true}) async {
    primerSubkategori = [];
    sekunderSubkategori = [];

    final futures = filteredAnggaran.map((anggaran) => _service.getKategoriByPeriode(
      anggaranId: anggaran.id,
      month: selectedMonthIndex,
      year: selectedYear,
    ));
    
    final results = await Future.wait(futures);

    for (var data in results) {
      for (var item in data) {
        if (item['jenis_kategori']?.toString().toLowerCase() == 'primer') {
          primerSubkategori.add(item);
        } else {
          sekunderSubkategori.add(item);
        }
      }
    }
    if (notify) notifyListeners();
  }

  // HITUNG SUMMARY
  void hitungSummary({bool notify = true}) {
    if (filteredAnggaran.isEmpty) {
      resetStatePeriode(keepRollover: true);
      if (notify) notifyListeners();
      return;
    }

    totalAnggaran = 0;
    totalTerpakai = 0;
    sisaAnggaran = 0;
    
    terisiPrimer = 0;
    terisiSekunder = 0;

    totalAnggaranPrimer = 0;
    totalAnggaranSekunder = 0;
    terpakaiPrimer = 0;
    terpakaiSekunder = 0;

    for (var cat in primerSubkategori) {
      terisiPrimer += (cat['nominal_dialokasikan'] as num?)?.toInt() ?? 0;
      terpakaiPrimer += (cat['nominal_terpakai'] as num?)?.toInt() ?? 0;
    }
    for (var cat in sekunderSubkategori) {
      terisiSekunder += (cat['nominal_dialokasikan'] as num?)?.toInt() ?? 0;
      terpakaiSekunder += (cat['nominal_terpakai'] as num?)?.toInt() ?? 0;
    }

    for (var item in filteredAnggaran) {
      debugPrint("DEBUG hitungSummary: Item ${item.namaAnggaran} - totalAnggaran: ${item.totalAnggaran} - alokasiId: ${item.alokasiId}");
      if (item.namaAnggaran.toLowerCase() == 'primer') {
        totalAnggaranPrimer += item.totalAnggaran;
      } else if (item.namaAnggaran.toLowerCase() == 'sekunder') {
        totalAnggaranSekunder += item.totalAnggaran;
      }
    }
    
    totalAnggaran = totalAnggaranPrimer + totalAnggaranSekunder + danaRolloverPeriode;
    totalTerpakai = terpakaiPrimer + terpakaiSekunder;
    sisaAnggaran = totalAnggaran - totalTerpakai;

    debugPrint("DEBUG hitungSummary: totalAnggaranPrimer=$totalAnggaranPrimer, terpakaiPrimer=$terpakaiPrimer, sisaAnggaranPrimer=$sisaAnggaranPrimer");
    debugPrint("DEBUG hitungSummary: totalAnggaranSekunder=$totalAnggaranSekunder, terpakaiSekunder=$terpakaiSekunder, sisaAnggaranSekunder=$sisaAnggaranSekunder");

    if (notify) notifyListeners();
  }

  // TAMBAH ANGGARAN
  Future<bool> tambahAnggaran({
    required String namaAnggaran,
    required String alokasiId,
    required DateTime periodeAwal,
    required DateTime periodeAkhir,
    required int totalAnggaran,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      await _service.tambahAnggaran(
        namaAnggaran: namaAnggaran,
        alokasiId: alokasiId,
        periodeAwal: periodeAwal,
        periodeAkhir: periodeAkhir,
        totalAnggaran: totalAnggaran,
      );

      await fetchAnggaran();

      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // TAMBAH KATEGORI
  Future<bool> tambahKategori({
    required String anggaranId,
    required String kategori,
    required String namaKategori,
    required int nominalDialokasikan,
    required String periodeAwal,
    required String periodeBerakhir,
  }) async {
    try {
      await _service.tambahKategori(
        anggaranId: anggaranId,
        kategori: kategori,
        namaKategori: namaKategori,
        nominalDialokasikan: nominalDialokasikan,
        periodeAwal: periodeAwal,
        periodeBerakhir: periodeBerakhir,
      );

      await fetchKategori(anggaranId);
      await loadAnggaranByPeriode(selectedMonthIndex, selectedYear);

      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }
}