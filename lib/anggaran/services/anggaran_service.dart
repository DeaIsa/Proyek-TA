import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/anggaran_model.dart';

class AnggaranService {
  final supabase = Supabase.instance.client;

  // GET semua anggaran
  Future<List<AnggaranModel>> getAnggaran() async {
    final user = supabase.auth.currentUser;
    final response = await supabase
        .from('anggaran')
        .select()
        .eq('user_id', user!.id)
        .order('created_at', ascending: false);
    
    debugPrint("=== 1. RAW JSON RESPONSE ANGGARAN ===");
    debugPrint("Jumlah Record: ${response.length}");
    if (response.isNotEmpty) {
      debugPrint("RAW FIRST ITEM: ${response.first}");
      debugPrint("KEYS FIRST ITEM: ${response.first.keys.toList()}");
    } else {
      debugPrint("Data anggaran kosong.");
    }
    debugPrint("=====================================");

    final mappedList = (response as List).map((item) => AnggaranModel.fromJson(item)).toList();
    
    debugPrint("=== 2. MAPPED ANGGARAN MODEL ===");
    for (var item in mappedList) {
      debugPrint("ID: ${item.id}, Nama: ${item.namaAnggaran}, AlokasiId: ${item.alokasiId}, Total: ${item.totalAnggaran}, Sisa: ${item.sisaTotalAnggaran}");
    }
    debugPrint("=================================");

    return mappedList;
  }

  // TAMBAH anggaran
  Future<void> tambahAnggaran({
    required String namaAnggaran,
    required String alokasiId,
    required DateTime periodeAwal,
    required DateTime periodeAkhir,
    required int totalAnggaran,
  }) async {
    final user = supabase.auth.currentUser;

    await supabase.from('anggaran').insert({
      'user_id': user!.id,
      'alokasi_id': alokasiId,
      'nama_anggaran': namaAnggaran,
      'total_anggaran': totalAnggaran,
      'sisa_total_anggaran': totalAnggaran,
    });
  }

  // TAMBAH kategori
  Future<void> tambahKategori({
    required String anggaranId,
    required String kategori,
    required String namaKategori,
    required int nominalDialokasikan,
    required String periodeAwal,
    required String periodeBerakhir,
  }) async {
    try {
      await supabase.from('detail_anggaran').insert({
        'anggaran_id': anggaranId,
        'jenis_kategori': kategori,
        'nama_kategori': namaKategori,
        'nominal_dialokasikan': nominalDialokasikan,
        'nominal_terpakai': 0,
        'periode_awal': periodeAwal,
        'periode_berakhir': periodeBerakhir,
      });
    } catch (e) {
      debugPrint("Insert detail_anggaran with periode_berakhir failed: $e, trying fallback with periode_akhir...");
      await supabase.from('detail_anggaran').insert({
        'anggaran_id': anggaranId,
        'jenis_kategori': kategori,
        'nama_kategori': namaKategori,
        'nominal_dialokasikan': nominalDialokasikan,
        'nominal_terpakai': 0,
        'periode_awal': periodeAwal,
        'periode_akhir': periodeBerakhir,
      });
    }
  }

  // GET kategori
  Future<List<dynamic>> getKategori(String anggaranId) async {
    final response = await supabase
        .from('detail_anggaran')
        .select()
        .eq('anggaran_id', anggaranId);

    return response;
  }

  Future<Map<String, int>> getLimitAlokasi({String? alokasiId}) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        return {'primer': 0, 'sekunder': 0};
      }

      String? targetAlokasiId = alokasiId;

      if (targetAlokasiId == null || targetAlokasiId.isEmpty) {
        final alokasi = await supabase
            .from('alokasi_keuangan')
            .select('id')
            .eq('userid', user.id)
            .order('createdat', ascending: false)
            .limit(1)
            .maybeSingle();
        
        if (alokasi != null) {
          targetAlokasiId = alokasi['id']?.toString();
        }
      }

      if (targetAlokasiId == null || targetAlokasiId.isEmpty) {
        return {'primer': 0, 'sekunder': 0};
      }

      final detail = await supabase
          .from('detail_alokasi')
          .select('kategori, nominal')
          .eq('alokasiid', targetAlokasiId);

      int primer = 0;
      int sekunder = 0;

      if (detail != null && detail is List) {
        for (final item in detail) {
          if (item['kategori'] == 'anggaran_primer') {
            primer = (item['nominal'] as num?)?.toInt() ?? 0;
          }

          if (item['kategori'] == 'anggaran_sekunder') {
            sekunder = (item['nominal'] as num?)?.toInt() ?? 0;
          }
        }
      }

      return {
        'primer': primer,
        'sekunder': sekunder,
      };
    } catch (e) {
      debugPrint("Error in getLimitAlokasi: $e");
      return {'primer': 0, 'sekunder': 0};
    }
  }
  Future<Map<String, List<String>>> getKategoriUntukAI() async {
    final user = supabase.auth.currentUser!;

    final anggaran = await supabase
        .from('anggaran')
        .select('id,nama_anggaran')
        .eq('user_id', user.id);

    Map<String, List<String>> hasil = {};
    for (final item in anggaran) {
      final detail = await supabase
          .from('detail_anggaran')
          .select('nama_kategori')
          .eq('anggaran_id', item['id']);

      hasil[item['nama_anggaran']] =
          detail.map<String>((e) => e['nama_kategori'] as String).toList();
    }

    return hasil;
  }

  // GET kategori berdasarkan periode
  Future<List<dynamic>> getKategoriByPeriode({
    required String anggaranId,
    required int month,
    required int year,
  }) async {
    final start = DateTime(year, month, 1).toIso8601String();
    final end = (month == 12
            ? DateTime(year + 1, 1, 1)
            : DateTime(year, month + 1, 1))
        .toIso8601String();

    try {
      final response = await supabase
          .from('detail_anggaran')
          .select()
          .eq('anggaran_id', anggaranId)
          .lt('periode_awal', end)
          .gte('periode_berakhir', start);

      return response;
    } catch (e) {
      debugPrint("Query getKategoriByPeriode with periode_berakhir error: $e, trying fallback to periode_akhir...");
      try {
        final response = await supabase
            .from('detail_anggaran')
            .select()
            .eq('anggaran_id', anggaranId)
            .lt('periode_awal', end)
            .gte('periode_akhir', start);

        return response;
      } catch (e2) {
        debugPrint("Fallback query getKategoriByPeriode failed: $e2");
        return [];
      }
    }
  }

  // =========================================================================
  // FITUR REVISI: HISTORI PERIODE & ROLLOVER (BERBASIS DETAIL_ANGGARAN)
  // =========================================================================

  /// 1. Mengambil data anggaran berdasarkan filter periode di detail_anggaran / alokasi_keuangan
  Future<List<AnggaranModel>> getAnggaranByPeriode(int month, int year) async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final start = DateTime(year, month, 1).toIso8601String();
    final end = (month == 12
            ? DateTime(year + 1, 1, 1)
            : DateTime(year, month + 1, 1))
        .toIso8601String();
        
    debugPrint("DEBUG getAnggaranByPeriode ($month/$year): start=$start, end=$end");

    // 1. Ambil alokasi_keuangan yang dibuat pada periode ini
    Set<String> targetAlokasiIds = {};
    try {
      final alokasiResp = await supabase
          .from('alokasi_keuangan')
          .select('id, createdat')
          .eq('userid', user.id)
          .gte('createdat', start)
          .lt('createdat', end);

      debugPrint("DEBUG getAnggaranByPeriode: alokasi_keuangan (createdat) = $alokasiResp");

      targetAlokasiIds = (alokasiResp as List)
          .map((e) => e['id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();
    } catch (e) {
      debugPrint("Query alokasi_keuangan by period failed/fallback: $e");
      try {
        final alokasiResp = await supabase
            .from('alokasi_keuangan')
            .select('id, created_at')
            .eq('user_id', user.id)
            .gte('created_at', start)
            .lt('created_at', end);

        debugPrint("DEBUG getAnggaranByPeriode: alokasi_keuangan (created_at) = $alokasiResp");

        targetAlokasiIds = (alokasiResp as List)
            .map((e) => e['id']?.toString() ?? '')
            .where((id) => id.isNotEmpty)
            .toSet();
      } catch (e2) {
        debugPrint("Fallback query alokasi_keuangan failed: $e2");
      }
    }
    
    debugPrint("DEBUG getAnggaranByPeriode: targetAlokasiIds=$targetAlokasiIds");

    // 2. Ambil master anggaran
    final allAnggaran = await getAnggaran();
    if (allAnggaran.isEmpty) return [];

    final anggaranIds = allAnggaran.map((a) => a.id).toList();

    // 3. Ambil detail_anggaran periode aktif
    Set<String> matchedDetailAnggaranIds = {};
    try {
      final response = await supabase
          .from('detail_anggaran')
          .select('anggaran_id')
          .filter('anggaran_id', 'in', anggaranIds)
          .lt('periode_awal', end)
          .gte('periode_berakhir', start);

      matchedDetailAnggaranIds = (response as List)
          .map((d) => d['anggaran_id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toSet();
    } catch (e) {
      debugPrint("Query detail_anggaran with periode_berakhir: $e, trying fallback to periode_akhir...");
      try {
        final response = await supabase
            .from('detail_anggaran')
            .select('anggaran_id')
            .filter('anggaran_id', 'in', anggaranIds)
            .lt('periode_awal', end)
            .gte('periode_akhir', start);

        matchedDetailAnggaranIds = (response as List)
            .map((d) => d['anggaran_id']?.toString() ?? '')
            .where((id) => id.isNotEmpty)
            .toSet();
      } catch (e2) {
        debugPrint("Fallback query detail_anggaran failed: $e2");
      }
    }

    // 4. Tampilkan anggaran jika:
    //    - a.alokasiId cocok dengan alokasi periode aktif, ATAU
    //    - memiliki detail pada periode aktif.
    final List<AnggaranModel> result = allAnggaran.where((a) {
      final hasAlokasiMatch = a.alokasiId != null && targetAlokasiIds.contains(a.alokasiId);
      final hasDetailMatch = matchedDetailAnggaranIds.contains(a.id);
      return hasAlokasiMatch || hasDetailMatch;
    }).toList();

    debugPrint("DEBUG getAnggaranByPeriode ($month/$year): matched ${result.length} of ${allAnggaran.length} anggaran (targetAlokasiIds: $targetAlokasiIds, detailMatch: $matchedDetailAnggaranIds)");
    return result;
  }

  /// 2. Menghitung total sisa anggaran dari bulan sebelumnya secara periodik
  Future<int> getSisaPeriodeSebelumnya({
    required int currentMonth,
    required int currentYear,
  }) async {
    int prevMonth = currentMonth - 1;
    int prevYear = currentYear;
    if (prevMonth < 1) {
      prevMonth = 12;
      prevYear -= 1;
    }

    final user = supabase.auth.currentUser;
    if (user == null) return 0;

    final allAnggaran = await getAnggaran();
    if (allAnggaran.isEmpty) return 0;

    final start = DateTime(prevYear, prevMonth, 1).toIso8601String();
    final end = (prevMonth == 12
            ? DateTime(prevYear + 1, 1, 1)
            : DateTime(prevYear, prevMonth + 1, 1))
        .toIso8601String();

    final anggaranIds = allAnggaran.map((a) => a.id).toList();

    List<dynamic> prevDetails = [];
    try {
      final response = await supabase
          .from('detail_anggaran')
          .select()
          .filter('anggaran_id', 'in', anggaranIds)
          .lt('periode_awal', end)
          .gte('periode_berakhir', start);

      prevDetails = response as List;
    } catch (e) {
      try {
        final response = await supabase
            .from('detail_anggaran')
            .select()
            .filter('anggaran_id', 'in', anggaranIds)
            .lt('periode_awal', end)
            .gte('periode_akhir', start);

        prevDetails = response as List;
      } catch (e2) {
        prevDetails = [];
      }
    }

    int totalSisa = 0;
    for (var d in prevDetails) {
      final dialokasikan = (d['nominal_dialokasikan'] as num?)?.toInt() ?? 0;
      final terpakai = (d['nominal_terpakai'] as num?)?.toInt() ?? 0;
      final sisa = dialokasikan - terpakai;
      if (sisa > 0) {
        totalSisa += sisa;
      }
    }
    return totalSisa;
  }

  /// 3. Validasi pencegahan rollover ganda ke database transaksi
  Future<bool> sudahAdaRollover({
    required String namaBulanLalu,
    required int tahunLalu,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return false;

      final response = await supabase
          .from('transaksi')
          .select('id')
          .eq('user_id', user.id)
          .or('judul_transaksi.ilike.%Sisa Anggaran $namaBulanLalu $tahunLalu%,judul_transaksi.ilike.%Rollover $namaBulanLalu $tahunLalu%,keterangan.ilike.%Pemindahan sisa anggaran periode $namaBulanLalu $tahunLalu%')
          .limit(1);

      return (response as List).isNotEmpty;
    } catch (e) {
      debugPrint("Error check sudahAdaRollover: $e");
      return false;
    }
  }

  // Helper format tanggal Indonesia (contoh: 03 Agu 2026)
  String formatTglIndo(DateTime dt) {
    const bulan = ["Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"];
    final d = dt.day.toString().padLeft(2, '0');
    final m = bulan[dt.month - 1];
    final y = dt.year;
    return "$d $m $y";
  }

  /// Mendapatkan detail status sisa dana untuk suatu periode (apakah belum diproses, pindah ke tabungan, atau rollover)
  Future<Map<String, dynamic>> getStatusSisaPeriode({
    required String namaBulan,
    required int bulan,
    required int tahun,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        return {'status': 'belum', 'text': 'Belum diproses', 'is_processed': false};
      }

      final response = await supabase
          .from('transaksi')
          .select()
          .eq('user_id', user.id)
          .eq('jenis_transaksi', 'pemasukan')
          .or('keterangan.ilike.%$namaBulan $tahun%,judul_transaksi.ilike.%$namaBulan $tahun%')
          .order('tanggal_transaksi', ascending: false)
          .limit(1);

      if ((response as List).isNotEmpty) {
        final trx = response.first;
        final tglStr = trx['tanggal_transaksi']?.toString() ?? trx['created_at']?.toString();
        DateTime? dt;
        if (tglStr != null) {
          dt = DateTime.tryParse(tglStr);
        }
        final formattedDate = dt != null ? formatTglIndo(dt) : '';

        if (trx['tabungan_id'] != null ||
            (trx['judul_transaksi']?.toString().toLowerCase().contains('sisa anggaran') ?? false) ||
            (trx['keterangan']?.toString().toLowerCase().contains('tabungan') ?? false)) {
          return {
            'status': 'tabungan',
            'text': formattedDate.isNotEmpty ? 'Dipindahkan ke Tabungan • $formattedDate' : 'Dipindahkan ke Tabungan',
            'is_processed': true,
            'tanggal_proses': dt,
          };
        } else {
          // Rollover ke periode anggaran
          String targetPeriode = '';
          final ket = trx['keterangan']?.toString() ?? '';
          final regex = RegExp(r'ke anggaran\s+([A-Za-z]+\s+\d{4})', caseSensitive: false);
          final match = regex.firstMatch(ket);
          if (match != null) {
            targetPeriode = match.group(1)!;
          } else if (dt != null) {
            const bulanList = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
            targetPeriode = "${bulanList[dt.month - 1]} ${dt.year}";
          }
          return {
            'status': 'anggaran',
            'text': formattedDate.isNotEmpty && targetPeriode.isNotEmpty
                ? 'Dialokasikan ke $targetPeriode • $formattedDate'
                : 'Dialokasikan ke ${targetPeriode.isNotEmpty ? targetPeriode : 'Anggaran'}',
            'is_processed': true,
            'target_periode': targetPeriode,
            'tanggal_proses': dt,
          };
        }
      }

      return {
        'status': 'belum',
        'text': 'Belum diproses',
        'is_processed': false,
      };
    } catch (e) {
      debugPrint("Error getStatusSisaPeriode: $e");
      return {
        'status': 'belum',
        'text': 'Belum diproses',
        'is_processed': false,
      };
    }
  }

  /// Mengambil semua periode lampau yang memiliki sisa dana dan BELUM DIPROSES
  Future<List<Map<String, dynamic>>> getUnprocessedSisaPeriods({
    required int currentMonth,
    required int currentYear,
    required List<String> anggaranIds,
  }) async {
    if (anggaranIds.isEmpty) return [];
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final sw = Stopwatch()..start();

    const bulanList = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    final List<Map<String, dynamic>> unprocessedList = [];

    // Tentukan rentang waktu (end = awal bulan depan dari currentMonth)
    final endTotal = (currentMonth == 12
            ? DateTime(currentYear + 1, 1, 1)
            : DateTime(currentYear, currentMonth + 1, 1))
        .toIso8601String();

    // Mundur 12 bulan dari currentMonth
    DateTime startCursor = DateTime(currentYear, currentMonth, 1);
    for (int i = 0; i < 12; i++) {
      startCursor = DateTime(startCursor.year, startCursor.month - 1, 1);
    }
    final startTotal = startCursor.toIso8601String();

    // 1. BATCH QUERY DETAIL ANGGARAN
    List<dynamic> allDetails = [];
    try {
      final response = await supabase
          .from('detail_anggaran')
          .select()
          .filter('anggaran_id', 'in', anggaranIds)
          .lt('periode_awal', endTotal)
          .gte('periode_berakhir', startTotal);
      allDetails = response as List;
    } catch (e) {
      try {
        final response = await supabase
            .from('detail_anggaran')
            .select()
            .filter('anggaran_id', 'in', anggaranIds)
            .lt('periode_awal', endTotal)
            .gte('periode_akhir', startTotal);
        allDetails = response as List;
      } catch (_) {}
    }

    // 2. BATCH QUERY TRANSAKSI ROLLOVER (Termasuk fallback data lama via sumber_input)
    final trxResponse = await supabase
        .from('transaksi')
        .select()
        .eq('user_id', user.id)
        .eq('jenis_transaksi', 'pemasukan')
        .eq('sumber_input', 'manual')
        .gte('tanggal_transaksi', startTotal)
        .order('tanggal_transaksi', ascending: false);

    final allRolloverTrx = trxResponse as List;
    debugPrint('CHECK STATUS BATCH: found ${allRolloverTrx.length} manual transactions in 12 months');

    // Fungsi lokal untuk periksa status dari memori
    Map<String, dynamic> checkStatusInMemory(String namaBulan, int bulan, int tahun) {
      final searchStr = "$namaBulan $tahun".toLowerCase();
      
      for (var trx in allRolloverTrx) {
        final ket = (trx['keterangan']?.toString() ?? '').toLowerCase();
        final judul = (trx['judul_transaksi']?.toString() ?? '').toLowerCase();
        String? sys = trx['jenis_sistem']?.toString();
        
        // Fallback update otomatis jenis_sistem di memori jika data lama
        if (sys == null) {
          if (judul.contains('sisa anggaran') || ket.contains('ke tabungan')) {
            sys = 'rollover_tabungan';
          } else if (judul.contains('rollover') || ket.contains('ke anggaran')) {
            sys = 'rollover_anggaran';
          }
        }
        
        // Pastikan transaksi ini ditujukan untuk sisa periode yg dicari
        if (ket.contains(searchStr) || judul.contains(searchStr)) {
          final tglStr = trx['tanggal_transaksi']?.toString() ?? trx['created_at']?.toString();
          DateTime? dt;
          if (tglStr != null) dt = DateTime.tryParse(tglStr);
          final formattedDate = dt != null ? formatTglIndo(dt) : '';
          
          if (trx['tabungan_id'] != null || sys == 'rollover_tabungan') {
            return {
              'status': 'tabungan',
              'text': formattedDate.isNotEmpty ? 'Dipindahkan ke Tabungan • $formattedDate' : 'Dipindahkan ke Tabungan',
              'is_processed': true,
              'tanggal_proses': dt,
            };
          } else if (sys == 'rollover_anggaran') {
            String targetPeriode = '';
            final regex = RegExp(r'ke anggaran\s+([A-Za-z]+\s+\d{4})', caseSensitive: false);
            final match = regex.firstMatch(trx['keterangan']?.toString() ?? '');
            if (match != null) {
              targetPeriode = match.group(1)!;
            } else if (dt != null) {
              targetPeriode = "${bulanList[dt.month - 1]} ${dt.year}";
            }
            return {
              'status': 'anggaran',
              'text': formattedDate.isNotEmpty && targetPeriode.isNotEmpty
                  ? 'Dialokasikan ke $targetPeriode • $formattedDate'
                  : 'Dialokasikan ke ${targetPeriode.isNotEmpty ? targetPeriode : 'Anggaran'}',
              'is_processed': true,
              'target_periode': targetPeriode,
              'tanggal_proses': dt,
            };
          }
        }
      }
      return {'status': 'belum', 'text': 'Belum diproses', 'is_processed': false};
    }

    // 3. GROUPING 12 BULAN DI MEMORI
    DateTime cursor = DateTime(currentYear, currentMonth, 1);
    for (int i = 1; i <= 12; i++) {
      cursor = DateTime(cursor.year, cursor.month - 1, 1);
      final checkMonth = cursor.month;
      final checkYear = cursor.year;
      final namaBulan = bulanList[checkMonth - 1];

      final startStr = DateTime(checkYear, checkMonth, 1).toIso8601String();
      final endStr = (checkMonth == 12
              ? DateTime(checkYear + 1, 1, 1)
              : DateTime(checkYear, checkMonth + 1, 1))
          .toIso8601String();

      // Filter detail anggaran untuk bulan ini
      final monthDetails = allDetails.where((d) {
        final pAwal = d['periode_awal']?.toString() ?? '';
        final pAkhir = d['periode_berakhir']?.toString() ?? d['periode_akhir']?.toString() ?? '';
        if (pAwal.isEmpty || pAkhir.isEmpty) return false;
        return pAwal.compareTo(endStr) < 0 && pAkhir.compareTo(startStr) >= 0;
      }).toList();

      if (monthDetails.isEmpty) continue;

      int totalDialokasikan = 0;
      int totalTerpakai = 0;
      for (var d in monthDetails) {
        totalDialokasikan += (d['nominal_dialokasikan'] as num?)?.toInt() ?? 0;
        totalTerpakai += (d['nominal_terpakai'] as num?)?.toInt() ?? 0;
      }

      final sisa = totalDialokasikan - totalTerpakai;
      if (sisa > 0) {
        final status = checkStatusInMemory(namaBulan, checkMonth, checkYear);
        if (!status['is_processed']) {
          unprocessedList.add({
            'bulan': checkMonth,
            'tahun': checkYear,
            'nama_bulan': namaBulan,
            'sisa': sisa,
            'status_info': status,
          });
        }
      }
    }

    unprocessedList.sort((a, b) {
      final dateA = DateTime(a['tahun'], a['bulan'], 1);
      final dateB = DateTime(b['tahun'], b['bulan'], 1);
      return dateA.compareTo(dateB);
    });

    sw.stop();
    debugPrint('ROLLOVER LOAD (getUnprocessedSisaPeriods): ${sw.elapsedMilliseconds} ms');
    return unprocessedList;
  }

  /// 4. Ambil total dana rollover yang dibawa ke anggaran pada periode aktif
  Future<int> getDanaRolloverPeriode({
    required int month,
    required int year,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return 0;

      final start = DateTime(year, month, 1).toIso8601String();
      final end = (month == 12
              ? DateTime(year + 1, 1, 1)
              : DateTime(year, month + 1, 1))
          .toIso8601String();

      final response = await supabase
          .from('transaksi')
          .select('nominal, tabungan_id, judul_transaksi, keterangan')
          .eq('user_id', user.id)
          .eq('jenis_transaksi', 'pemasukan')
          .or('judul_transaksi.ilike.%Rollover%,keterangan.ilike.%ke anggaran%')
          .gte('tanggal_transaksi', start)
          .lt('tanggal_transaksi', end);

      int totalRollover = 0;
      for (var item in response) {
        if (item['tabungan_id'] == null) {
          totalRollover += (item['nominal'] as num?)?.toInt() ?? 0;
        }
      }
      return totalRollover;
    } catch (e) {
      debugPrint("Error getDanaRolloverPeriode: $e");
      return 0;
    }
  }

  /// Ambil daftar transaksi rollover masuk untuk suatu periode
  Future<List<Map<String, dynamic>>> getRolloverTransactionsForPeriod({
    required int month,
    required int year,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return [];

      final start = DateTime(year, month, 1).toIso8601String();
      final end = (month == 12
              ? DateTime(year + 1, 1, 1)
              : DateTime(year, month + 1, 1))
          .toIso8601String();

      final response = await supabase
          .from('transaksi')
          .select()
          .eq('user_id', user.id)
          .eq('jenis_transaksi', 'pemasukan')
          .eq('sumber_input', 'manual')
          .gte('tanggal_transaksi', start)
          .lt('tanggal_transaksi', end);

      final List<Map<String, dynamic>> results = [];
      for (var item in response) {
        String? sys = item['jenis_sistem']?.toString();
        
        // Fallback untuk data lama
        if (sys == null) {
          final ket = (item['keterangan']?.toString() ?? '').toLowerCase();
          final judul = (item['judul_transaksi']?.toString() ?? '').toLowerCase();
          if (judul.contains('rollover') || ket.contains('ke anggaran')) {
            sys = 'rollover_anggaran';
          }
        }

        if (sys == 'rollover_anggaran' && item['tabungan_id'] == null) {
          results.add(Map<String, dynamic>.from(item));
        }
      }
      return results;
    } catch (e) {
      debugPrint("Error getRolloverTransactionsForPeriod: $e");
      return [];
    }
  }

  /// 5. Rollover ke Tabungan (Mencatat transaksi & update saldo tabungan)
  Future<bool> rolloverKeTabungan({
    String? tabunganId,
    required int nominal,
    required String namaBulanLalu,
    required int tahunLalu,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return false;

      String targetId = tabunganId ?? '';
      String targetNama = 'Tabungan';
      if (targetId.isEmpty) {
        final userTabungan = await supabase
            .from('tabungan')
            .select('id, nama_tabungan, saldo')
            .eq('user_id', user.id)
            .order('created_at', ascending: false)
            .limit(1);

        if ((userTabungan as List).isEmpty) {
          debugPrint("User tidak memiliki akun tabungan untuk rollover.");
          return false;
        }
        targetId = userTabungan.first['id'].toString();
        targetNama = userTabungan.first['nama_tabungan']?.toString() ?? 'Tabungan';
      } else {
        try {
          final t = await supabase.from('tabungan').select('nama_tabungan').eq('id', targetId).single();
          targetNama = t['nama_tabungan']?.toString() ?? 'Tabungan';
        } catch (_) {}
      }

      // 1. Catat ke tabel transaksi (sumber_input 'manual')
      await supabase.from('transaksi').insert({
        'user_id': user.id,
        'jenis_transaksi': 'pemasukan',
        'tabungan_id': targetId,
        'judul_transaksi': 'Sisa Anggaran $namaBulanLalu $tahunLalu',
        'nominal': nominal,
        'tanggal_transaksi': DateTime.now().toIso8601String(),
        'keterangan': 'Pemindahan sisa anggaran periode $namaBulanLalu $tahunLalu ke Tabungan $targetNama',
        'sumber_input': 'manual',
        'jenis_sistem': 'rollover_tabungan',
      });

      // 2. Update saldo tabungan penerima
      final tabungan = await supabase
          .from('tabungan')
          .select('saldo')
          .eq('id', targetId)
          .single();
      final saldoLama = (tabungan['saldo'] as num?)?.toInt() ?? 0;

      await supabase.from('tabungan').update({
        'saldo': saldoLama + nominal,
      }).eq('id', targetId);

      return true;
    } catch (e) {
      debugPrint("Error rolloverKeTabungan: $e");
      return false;
    }
  }

  /// 6. Rollover ke Anggaran (Hanya mencatat transaksi tanpa mengubah master anggaran permanen)
  Future<bool> rolloverKeAnggaran({
    String? targetDetailAnggaranId,
    required int nominal,
    required String namaBulanLalu,
    required int tahunLalu,
    required String namaBulanTujuan,
    required int tahunTujuan,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return false;

      // HANYA mencatat transaksi pemasukan rollover (dana tambahan)
      // TIDAK MENGUBAH tabel anggaran asli di database secara permanen
      // Gunakan sumber_input 'manual' agar mematuhi constraint database
      final Map<String, dynamic> insertPayload = {
        'user_id': user.id,
        'jenis_transaksi': 'pemasukan',
        'judul_transaksi': 'Rollover $namaBulanLalu $tahunLalu',
        'nominal': nominal,
        'tanggal_transaksi': DateTime.now().toIso8601String(),
        'keterangan': 'Pemindahan sisa anggaran periode $namaBulanLalu $tahunLalu ke anggaran $namaBulanTujuan $tahunTujuan',
        'sumber_input': 'manual',
        'jenis_sistem': 'rollover_anggaran',
      };

      if (targetDetailAnggaranId != null && targetDetailAnggaranId.trim().isNotEmpty) {
        insertPayload['detail_anggaran_id'] = targetDetailAnggaranId.trim();
      }

      await supabase.from('transaksi').insert(insertPayload);
      debugPrint("[AnggaranService] Berhasil insert transaksi rollover ke anggaran $namaBulanTujuan $tahunTujuan");

      return true;
    } catch (e) {
      debugPrint("Error rolloverKeAnggaran: $e");
      return false;
    }
  }

  /// 6b. Rollover ke Beberapa Subkategori Anggaran (Update nominal_dialokasikan & catat transaksi)
  Future<bool> rolloverMultiSubkategoriKeAnggaran({
    required String namaBulanLalu,
    required int tahunLalu,
    required String namaBulanTujuan,
    required int tahunTujuan,
    required Map<String, int> alokasiNominalMap,
    required List<Map<String, dynamic>> subkategoriList,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return false;

      for (var sub in subkategoriList) {
        final String detailId = sub['id']?.toString() ?? '';
        final int nominalTambah = alokasiNominalMap[detailId] ?? 0;
        if (nominalTambah <= 0 || detailId.isEmpty) continue;

        final currentNominal = (sub['nominal_dialokasikan'] as num?)?.toInt() ?? 0;
        await supabase.from('detail_anggaran').update({
          'nominal_dialokasikan': currentNominal + nominalTambah,
        }).eq('id', detailId);

        await rolloverKeAnggaran(
          targetDetailAnggaranId: detailId,
          nominal: nominalTambah,
          namaBulanLalu: namaBulanLalu,
          tahunLalu: tahunLalu,
          namaBulanTujuan: namaBulanTujuan,
          tahunTujuan: tahunTujuan,
        );
      }
      return true;
    } catch (e) {
      debugPrint("Error rolloverMultiSubkategoriKeAnggaran: $e");
      return false;
    }
  }


  /// 7. Mengambil subkategori yang tersedia untuk dialokasikan dana tambahan
  Future<List<Map<String, dynamic>>> getSubkategoriTersediaUntukAlokasi({
    required int month,
    required int year,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return [];

      final allAnggaran = await getAnggaran();
      if (allAnggaran.isEmpty) return [];

      final Map<String, String> masterAnggaranMap = {};
      for (var a in allAnggaran) {
        final key = a.namaAnggaran.toLowerCase();
        if (!masterAnggaranMap.containsKey(key)) {
          masterAnggaranMap[key] = a.id;
        }
      }

      final start = DateTime(year, month, 1).toIso8601String();
      final end = (month == 12
              ? DateTime(year + 1, 1, 1)
              : DateTime(year, month + 1, 1))
          .toIso8601String();

      final anggaranIds = allAnggaran.map((a) => a.id).toList();

      // Ambil detail_anggaran HANYA pada periode aktif saat ini
      List<dynamic> currentDetailList = [];
      try {
        final response = await supabase
            .from('detail_anggaran')
            .select()
            .filter('anggaran_id', 'in', anggaranIds)
            .lt('periode_awal', end)
            .gte('periode_berakhir', start);
        currentDetailList = response as List;
      } catch (e) {
        try {
          final response = await supabase
              .from('detail_anggaran')
              .select()
              .filter('anggaran_id', 'in', anggaranIds)
              .lt('periode_awal', end)
              .gte('periode_akhir', start);
          currentDetailList = response as List;
        } catch (_) {}
      }

      final List<Map<String, dynamic>> subkategoriList = [];

      // Masukkan HANYA detail_anggaran periode aktif
      for (var d in currentDetailList) {
        final nama = d['nama_kategori']?.toString() ?? '';
        final jenis = (d['jenis_kategori']?.toString() ?? 'primer').toLowerCase();
        subkategoriList.add({
          'id': d['id']?.toString(),
          'anggaran_id': d['anggaran_id']?.toString() ?? masterAnggaranMap[jenis] ?? '',
          'nama_kategori': nama,
          'jenis_kategori': jenis,
          'nominal_dialokasikan': (d['nominal_dialokasikan'] as num?)?.toInt() ?? 0,
          'nominal_terpakai': (d['nominal_terpakai'] as num?)?.toInt() ?? 0,
          'is_existing_in_period': true,
        });
      }

      // Urutkan: Primer terlebih dahulu, kemudian nama kategori
      subkategoriList.sort((a, b) {
        final jenisA = a['jenis_kategori'] == 'primer' ? 0 : 1;
        final jenisB = b['jenis_kategori'] == 'primer' ? 0 : 1;
        if (jenisA != jenisB) return jenisA.compareTo(jenisB);
        return (a['nama_kategori'] as String).compareTo(b['nama_kategori'] as String);
      });

      return subkategoriList;
    } catch (e) {
      debugPrint("Error getSubkategoriTersediaUntukAlokasi: $e");
      return [];
    }
  }

  /// 8. Mengalokasikan dana rollover ke satu atau beberapa subkategori anggaran
  Future<bool> alokasikanDanaRollover({
    required int month,
    required int year,
    required Map<String, int> alokasiNominalMap,
    required List<Map<String, dynamic>> subkategoriList,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return false;

      final start = DateTime(year, month, 1).toIso8601String();
      final end = (month == 12
              ? DateTime(year + 1, 1, 1)
              : DateTime(year, month + 1, 1))
          .toIso8601String();

      // 1. Ambil transaksi rollover unallocated pada periode ini
      final unallocatedList = (await getRolloverTransactionsForPeriod(
        month: month,
        year: year,
      )).where((t) => t['detail_anggaran_id'] == null || t['detail_anggaran_id'].toString().isEmpty).toList();

      final int totalMauDialokasikan = alokasiNominalMap.values.fold(0, (sum, val) => sum + (val > 0 ? val : 0));
      if (totalMauDialokasikan <= 0) return false;

      final int totalUnallocatedTersedia = unallocatedList.fold(0, (sum, t) => sum + ((t['nominal'] as num?)?.toInt() ?? 0));
      if (totalMauDialokasikan > totalUnallocatedTersedia) {
        debugPrint("Total alokasi ($totalMauDialokasikan) melebihi unallocated rollover ($totalUnallocatedTersedia)");
        return false;
      }

      // 2. Untuk setiap subkategori yang mendapat alokasi > 0:
      final List<Map<String, dynamic>> alokasiBerhasil = [];

      for (var sub in subkategoriList) {
        final String nama = sub['nama_kategori']?.toString() ?? '';
        final String jenis = (sub['jenis_kategori']?.toString() ?? 'primer').toLowerCase();
        final String key = '$jenis:$nama'.toLowerCase();
        final int nominalTambah = alokasiNominalMap[key] ?? (sub['id'] != null ? (alokasiNominalMap[sub['id']] ?? 0) : 0);

        if (nominalTambah <= 0) continue;

        final String detailId = sub['id']?.toString() ?? '';
        if (detailId.isEmpty) continue;

        // Update limit subkategori periode aktif (tambah nominal rollover)
        final currentNominal = (sub['nominal_dialokasikan'] as num?)?.toInt() ?? 0;
        await supabase.from('detail_anggaran').update({
          'nominal_dialokasikan': currentNominal + nominalTambah,
        }).eq('id', detailId);

        alokasiBerhasil.add({
          'detail_id': detailId,
          'nama_kategori': nama,
          'nominal': nominalTambah,
        });
      }

      // 3. Update / distribusikan unallocated transaksi rollover di tabel transaksi
      int trxIndex = 0;
      for (var alok in alokasiBerhasil) {
        final String targetDetailId = alok['detail_id']?.toString() ?? '';
        int remainingAlokNominal = alok['nominal'] as int;

        while (remainingAlokNominal > 0 && trxIndex < unallocatedList.length) {
          final currentTrx = unallocatedList[trxIndex];
          final currentTrxId = currentTrx['id'].toString();
          final int trxNominal = (currentTrx['nominal'] as num?)?.toInt() ?? 0;

          if (trxNominal <= remainingAlokNominal) {
            // Seluruh nominal transaksi ini dicakup oleh alokasi ini
            await supabase.from('transaksi').update({
              'detail_anggaran_id': targetDetailId,
              'keterangan': '${currentTrx['keterangan'] ?? ''} (Dialokasikan ke ${alok['nama_kategori']})',
            }).eq('id', currentTrxId);

            remainingAlokNominal -= trxNominal;
            trxIndex++;
          } else {
            // Transaksi lebih besar dari alokasi -> update bagian ini dan buat sisa transaksi unallocated
            await supabase.from('transaksi').update({
              'nominal': remainingAlokNominal,
              'detail_anggaran_id': targetDetailId,
              'keterangan': '${currentTrx['keterangan'] ?? ''} (Dialokasikan ke ${alok['nama_kategori']})',
            }).eq('id', currentTrxId);

            final int sisaTrxNominal = trxNominal - remainingAlokNominal;
            await supabase.from('transaksi').insert({
              'user_id': user.id,
              'jenis_transaksi': 'pemasukan',
              'judul_transaksi': currentTrx['judul_transaksi'] ?? 'Rollover',
              'nominal': sisaTrxNominal,
              'tanggal_transaksi': currentTrx['tanggal_transaksi'] ?? DateTime.now().toIso8601String(),
              'keterangan': currentTrx['keterangan'] ?? 'Sisa dana rollover belum dialokasikan',
              'sumber_input': 'manual',
              'detail_anggaran_id': null,
            });

            remainingAlokNominal = 0;
            break;
          }
        }
      }

      return true;
    } catch (e) {
      debugPrint("Error alokasikanDanaRollover: $e");
      return false;
    }
  }
}