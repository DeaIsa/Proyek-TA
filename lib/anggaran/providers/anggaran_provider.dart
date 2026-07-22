import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../models/anggaran_model.dart';
import '../services/anggaran_service.dart';

class AnggaranProvider with ChangeNotifier {
  final AnggaranService _service = AnggaranService();

  AnggaranProvider() {
    fetchAnggaran();
  }

  List<AnggaranModel> anggaranList = [];
  List<AnggaranModel> filteredAnggaran = [];

  bool isLoading = false;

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

  // SISA ANGGARAN (Dihitung dari Total - Terpakai)
  int get sisaAnggaranPrimer => totalAnggaranPrimer - terpakaiPrimer;
  int get sisaAnggaranSekunder => totalAnggaranSekunder - terpakaiSekunder;

  // AGGREGATE DASHBOARD
  int get totalLimitAwal => limitAwalPrimer + limitAwalSekunder;
  int get totalDanaTambahan => danaTambahanPrimer + danaTambahanSekunder;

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

  String selectedMonth = 'Januari';
  int selectedYear = DateTime.now().year;
  final List<int> yearList = [2022, 2023, 2024, 2025, 2026, 2027, 2028, 2029, 2030];

  void filterAnggaranByMonth() {
    int monthIndex = monthList.indexOf(selectedMonth) + 1;
    int filterValue = selectedYear * 100 + monthIndex;
    
    filteredAnggaran = anggaranList.where((anggaran) {
      if (anggaran.periodeAwal != null && anggaran.periodeAkhir != null) {
        int awalValue = anggaran.periodeAwal!.year * 100 + anggaran.periodeAwal!.month;
        int akhirValue = anggaran.periodeAkhir!.year * 100 + anggaran.periodeAkhir!.month;
        return awalValue <= filterValue && akhirValue >= filterValue;
      } else if (anggaran.periodeAwal != null) {
        int awalValue = anggaran.periodeAwal!.year * 100 + anggaran.periodeAwal!.month;
        return awalValue == filterValue;
      } else if (anggaran.periodeAkhir != null) {
        int akhirValue = anggaran.periodeAkhir!.year * 100 + anggaran.periodeAkhir!.month;
        return akhirValue == filterValue;
      }
      return false;
    }).toList();
  }

  Future<void> _updateLimitAwal() async {
    debugPrint("===== DEBUG _updateLimitAwal() =====");
    limitAwalPrimer = 0;
    limitAwalSekunder = 0;

    Set<String> uniqueAlokasiIds = {};
    for (var a in filteredAnggaran) {
      debugPrint("Item anggaran: ID=${a.id}, nama=${a.namaAnggaran}, alokasiId=${a.alokasiId}");
      if (a.alokasiId != null) {
        uniqueAlokasiIds.add(a.alokasiId!);
      }
    }

    debugPrint("uniqueAlokasiIds result: $uniqueAlokasiIds");

    for (var alId in uniqueAlokasiIds) {
      final limit = await _service.getLimitAlokasi(alokasiId: alId);
      debugPrint("getLimitAlokasi($alId) returned: $limit");
      limitAwalPrimer += limit['primer'] ?? 0;
      limitAwalSekunder += limit['sekunder'] ?? 0;
    }
    
    debugPrint("AFTER LOOP limitAwalPrimer=$limitAwalPrimer, limitAwalSekunder=$limitAwalSekunder");
    
    limitPrimer = limitAwalPrimer;
    limitSekunder = limitAwalSekunder;
  }

  Future<void> changeMonth(String month) async {
    isLoading = true;
    notifyListeners();

    selectedMonth = month;
    filterAnggaranByMonth();
    await _updateLimitAwal();
    await loadSemuakategori();
    hitungSummary();

    isLoading = false;
    notifyListeners();
  }

  Future<void> changeYear(int year) async {
    isLoading = true;
    notifyListeners();

    selectedYear = year;
    filterAnggaranByMonth();
    debugPrint("filteredAnggaran = ${filteredAnggaran.length}");

    for (final a in filteredAnggaran) {
      debugPrint(
        "nama=${a.namaAnggaran}, "
        "alokasiId=${a.alokasiId}, "
        "periodeAwal=${a.periodeAwal}, "
        "periodeAkhir=${a.periodeAkhir}"
  );
}
    await _updateLimitAwal();
    await loadSemuakategori();
    hitungSummary();

    isLoading = false;
    notifyListeners();
  }

  // KATEGORI
  List<Map<String, dynamic>> primerSubkategori = [];
  List<Map<String, dynamic>> sekunderSubkategori = [];

  // FETCH ANGGARAN
  Future<void> fetchAnggaran() async {
    isLoading = true;
    notifyListeners();

    try {
      anggaranList = await _service.getAnggaran();
      
      debugPrint('DEBUG: Jumlah anggaran setelah diambil: ${anggaranList.length}');
      print('JUMLAH ANGGARAN: ${anggaranList.length}');

      filterAnggaranByMonth();
      await _updateLimitAwal();

      await loadSemuakategori();
      hitungSummary();

    } catch (e) {
      print('ERROR FETCH ANGGARAN = $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // FETCH KATEGORI
  Future<void> fetchKategori(String anggaranId) async {
    try {
      final data = await _service.getKategori(anggaranId);

      primerSubkategori = [];
      sekunderSubkategori = [];

      for (var item in data) {
        if (item['jenis_kategori'] == 'primer') {
          primerSubkategori.add(item);
        } else {
          sekunderSubkategori.add(item);
        }
      }

      hitungSummary();

      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> loadSemuakategori() async {
    primerSubkategori = [];
    sekunderSubkategori = [];

    for (var anggaran in filteredAnggaran) {
      debugPrint('DEBUG: id anggaran = ${anggaran.id}');
      debugPrint('DEBUG: nama anggaran = ${anggaran.namaAnggaran}');
      final data = await _service.getKategori(anggaran.id);
      debugPrint('DEBUG: hasil getKategori = $data');
      debugPrint('DEBUG: jumlah kategori yang diterima = ${data.length}');

      print('${anggaran.namaAnggaran} -> ${data.length} kategori',);

      for (var item in data) {
        debugPrint('DEBUG: item kategori = $item');
        if(item['jenis_kategori'] == 'primer') {
          primerSubkategori.add(item);
        } else {
          sekunderSubkategori.add(item);
        }
      }
    }
    debugPrint('DEBUG: total primerSubkategori = ${primerSubkategori.length}');
    debugPrint('DEBUG: total sekunderSubkategori = ${sekunderSubkategori.length}');
    notifyListeners();
  }

  // HITUNG SUMMARY
  void hitungSummary() {
    totalAnggaran = 0;
    totalTerpakai = 0;
    sisaAnggaran = 0;
    
    limitPrimer = 0;
    limitSekunder = 0;
    terisiPrimer = 0;
    terisiSekunder = 0;

    totalAnggaranPrimer = 0;
    totalAnggaranSekunder = 0;
    terpakaiPrimer = 0;
    terpakaiSekunder = 0;

    for (var item in filteredAnggaran) {
      totalAnggaran += item.totalAnggaran;
      sisaAnggaran += item.sisaTotalAnggaran;
      
      if (item.namaAnggaran.toLowerCase() == 'primer') {
        limitPrimer += item.totalAnggaran;
      } else if (item.namaAnggaran.toLowerCase() == 'sekunder') {
        limitSekunder += item.totalAnggaran;
      }
    }
    totalTerpakai = totalAnggaran - sisaAnggaran;
    
    for (var cat in primerSubkategori) {
      terisiPrimer += (cat['nominal_dialokasikan'] as num?)?.toInt() ?? 0;
      terpakaiPrimer += (cat['nominal_terpakai'] as num?)?.toInt() ?? 0;
    }
    for (var cat in sekunderSubkategori) {
      terisiSekunder += (cat['nominal_dialokasikan'] as num?)?.toInt() ?? 0;
      terpakaiSekunder += (cat['nominal_terpakai'] as num?)?.toInt() ?? 0;
    }

    totalAnggaranPrimer = terisiPrimer;
    totalAnggaranSekunder = terisiSekunder;

    notifyListeners();
    debugPrint("===== HITUNG SUMMARY =====");
debugPrint("totalAnggaran = $totalAnggaran");
    debugPrint("totalTerpakai = $totalTerpakai");
    debugPrint("sisaAnggaran = $sisaAnggaran");
    debugPrint("terisiPrimer = $terisiPrimer");
    debugPrint("terisiSekunder = $terisiSekunder");
    debugPrint("limitPrimer = $limitPrimer");
    debugPrint("limitSekunder = $limitSekunder");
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
  }) async {
    try {
      await _service.tambahKategori(
        anggaranId: anggaranId,
        kategori: kategori,
        namaKategori: namaKategori,
        nominalDialokasikan: nominalDialokasikan,
      );

      await fetchKategori(anggaranId);
      await fetchAnggaran();

      return true;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }
}