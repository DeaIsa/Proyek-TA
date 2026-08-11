import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/transaksi_model.dart';

class TransaksiService {
  final supabase = Supabase.instance.client;

  // ─────────────────────────────────────────────────────────────────────────
  // GET transaksi milik user yang sedang login (Legacy)
  // ─────────────────────────────────────────────────────────────────────────
  Future<List<dynamic>> getTransaksi() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];
    final response = await supabase
        .from('transaksi')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .order('tanggal_transaksi', ascending: false);
    return response;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // GET transaksi berdasarkan periode bulan dan tahun
  // ─────────────────────────────────────────────────────────────────────────
  Future<List<TransaksiModel>> getTransaksiByPeriode(
    int month,
    int year,
  ) async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final start = DateTime(year, month, 1);
    final end = month == 12
        ? DateTime(year + 1, 1, 1)
        : DateTime(year, month + 1, 1);

    final response = await supabase
        .from('transaksi')
        .select()
        .eq('user_id', user.id)
        .gte('tanggal_transaksi', start.toIso8601String())
        .lt('tanggal_transaksi', end.toIso8601String())
        .order('tanggal_transaksi', ascending: false)
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => TransaksiModel.fromJson(item))
        .toList();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAMBAH transaksi
  //
  // Pengeluaran (detail_anggaran_id wajib):
  //   • detail_anggaran.nominal_terpakai += nominal
  //   • anggaran.sisa_total_anggaran     -= nominal
  //
  // Pemasukan ke tabungan (tabungan_id wajib):
  //   • tabungan.saldo_saat_ini += nominal
  //
  // Pemasukan ke anggaran (detail_anggaran_id wajib):
  //   • detail_anggaran.nominal_dialokasikan += nominal
  //   • anggaran.total_anggaran              += nominal
  //   • anggaran.sisa_total_anggaran         += nominal
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> tambahTransaksi({
    required String jenisTransaksi,      // "pemasukan" | "pengeluaran"
    required String judulTransaksi,
    required int nominal,
    required DateTime tanggalTransaksi,
    String? detailAnggaranId,            // nullable
    String? tabunganId,                  // nullable
    String? keterangan,
    String sumberInput = 'manual',
  }) async {
    final user = supabase.auth.currentUser;
    debugPrint("========== TAMBAH TRANSAKSI ==========");
    debugPrint("jenis = $jenisTransaksi");
    debugPrint("detailAnggaranId = $detailAnggaranId");
    debugPrint("tabunganId = $tabunganId");
    debugPrint("judul = $judulTransaksi");
    debugPrint("nominal = $nominal");

    // 1. INSERT transaksi
    await supabase.from('transaksi').insert({
      'user_id': user!.id,
      'jenis_transaksi': jenisTransaksi,
      'detail_anggaran_id': detailAnggaranId,
      'tabungan_id': tabunganId,
      'judul_transaksi': judulTransaksi,
      'nominal': nominal,
      'tanggal_transaksi': tanggalTransaksi.toIso8601String(),
      'keterangan': keterangan,
      'sumber_input': sumberInput,
    });
    debugPrint("INSERT TRANSAKSI BERHASIL");

    // 2. Update tabel relasi sesuai jenis transaksi
    if (jenisTransaksi == 'pengeluaran') {
      await _terapkanPengeluaran(
        detailAnggaranId: detailAnggaranId!,
        nominal: nominal,
      );
    } else if (jenisTransaksi == 'pemasukan') {
      if (tabunganId != null) {
        debugPrint("MASUK _terapkanPemasukanTabungan");
        await _terapkanPemasukanTabungan(
          tabunganId: tabunganId,
          nominal: nominal,
        );
      } if (detailAnggaranId != null) {
        debugPrint("MASUK _terapkanPemasukanAnggaran");
        await _terapkanPemasukanAnggaran(
          detailAnggaranId: detailAnggaranId,
          nominal: nominal,
        );
      }
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // UPDATE transaksi
  //
  // Alur:
  //   1. Fetch data transaksi lama dari DB
  //   2. Rollback efek transaksi lama
  //   3. UPDATE row transaksi
  //   4. Terapkan efek transaksi baru
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> updateTransaksi({
    required String id,
    required String jenisTransaksiBaru,
    required String judulTransaksi,
    required int nominalBaru,
    required DateTime tanggalTransaksi,
    String? detailAnggaranIdBaru,
    String? tabunganIdBaru,
    String? keterangan,
  }) async {
    // 1. Fetch data transaksi lama
    final trxLama = await supabase
        .from('transaksi')
        .select()
        .eq('id', id)
        .single();

    final jenisLama = trxLama['jenis_transaksi'] as String;
    final nominalLama = trxLama['nominal'] as int;
    final detailAnggaranIdLama = trxLama['detail_anggaran_id'] as String?;
    final tabunganIdLama = trxLama['tabungan_id'] as String?;

    // 2. Rollback efek transaksi lama
    await _rollback(
      jenisTransaksi: jenisLama,
      nominal: nominalLama,
      detailAnggaranId: detailAnggaranIdLama,
      tabunganId: tabunganIdLama,
    );

    // 3. UPDATE row transaksi
    await supabase.from('transaksi').update({
      'jenis_transaksi': jenisTransaksiBaru,
      'detail_anggaran_id': detailAnggaranIdBaru,
      'tabungan_id': tabunganIdBaru,
      'judul_transaksi': judulTransaksi,
      'nominal': nominalBaru,
      'tanggal_transaksi': tanggalTransaksi.toIso8601String(),
      'keterangan': keterangan,
    }).eq('id', id);

    // 4. Terapkan efek transaksi baru
    if (jenisTransaksiBaru == 'pengeluaran') {
      await _terapkanPengeluaran(
        detailAnggaranId: detailAnggaranIdBaru!,
        nominal: nominalBaru,
      );
    } else if (jenisTransaksiBaru == 'pemasukan') {
      if (tabunganIdBaru != null) {
        await _terapkanPemasukanTabungan(
          tabunganId: tabunganIdBaru,
          nominal: nominalBaru,
        );
      } else if (detailAnggaranIdBaru != null) {
        await _terapkanPemasukanAnggaran(
          detailAnggaranId: detailAnggaranIdBaru,
          nominal: nominalBaru,
        );
      }
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HAPUS transaksi
  //
  // Alur:
  //   1. Fetch data transaksi
  //   2. Rollback seluruh efek
  //   3. DELETE row transaksi
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> hapusTransaksi(String transaksiId) async {
    // 1. Fetch data transaksi yang akan dihapus
    final trx = await supabase
        .from('transaksi')
        .select()
        .eq('id', transaksiId)
        .single();

    final jenisTransaksi = trx['jenis_transaksi'] as String;
    final nominal = trx['nominal'] as int;
    final detailAnggaranId = trx['detail_anggaran_id'] as String?;
    final tabunganId = trx['tabungan_id'] as String?;

    // 2. Rollback seluruh efek
    await _rollback(
      jenisTransaksi: jenisTransaksi,
      nominal: nominal,
      detailAnggaranId: detailAnggaranId,
      tabunganId: tabunganId,
    );

    // 3. DELETE row transaksi
    await supabase.from('transaksi').delete().eq('id', transaksiId);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PRIVATE HELPERS
  // ─────────────────────────────────────────────────────────────────────────

  /// Terapkan efek pengeluaran:
  /// - detail_anggaran.nominal_terpakai += nominal
  /// - anggaran.sisa_total_anggaran     -= nominal
  Future<void> _terapkanPengeluaran({
    required String detailAnggaranId,
    required int nominal,
  }) async {
    final detail = await supabase
        .from('detail_anggaran')
        .select('nominal_terpakai, anggaran_id')
        .eq('id', detailAnggaranId)
        .single();

    final nominalTerpakai = detail['nominal_terpakai'] as int;
    final anggaranId = detail['anggaran_id'] as String;

    await supabase.from('detail_anggaran').update({
      'nominal_terpakai': nominalTerpakai + nominal,
    }).eq('id', detailAnggaranId);


    final anggaran = await supabase
        .from('anggaran')
        .select('sisa_total_anggaran')
        .eq('id', anggaranId)
        .single();

    final sisaTotal = anggaran['sisa_total_anggaran'] as int;

    await supabase.from('anggaran').update({
      'sisa_total_anggaran': sisaTotal - nominal,
    }).eq('id', anggaranId);
  }

  /// Terapkan efek pemasukan ke tabungan:
  /// - tabungan.saldo_saat_ini += nominal
  Future<void> _terapkanPemasukanTabungan({
    required String tabunganId,
    required int nominal,
  }) async {
    debugPrint("=== MASUK _terapkanPemasukanTabungan ===");
    debugPrint("tabunganId = $tabunganId");
    debugPrint("nominal = $nominal");
    final tabungan = await supabase
        .from('tabungan')
        .select('saldo')
        .eq('id', tabunganId)
        .single();

    final saldoSaatIni = tabungan['saldo'] as int;
    debugPrint("SALDO SEBELUM = $saldoSaatIni");
    await supabase.from('tabungan').update({
      'saldo': saldoSaatIni + nominal,
    }).eq('id', tabunganId);

    final cek = await supabase
    .from('tabungan')
    .select('saldo')
    .eq('id', tabunganId)
    .single();
    debugPrint("SALDO SESUDAH = ${cek['saldo']}");
  }

  /// Terapkan efek pemasukan ke anggaran:
  /// - detail_anggaran.nominal_dialokasikan += nominal
  /// - anggaran.total_anggaran              += nominal
  /// - anggaran.sisa_total_anggaran         += nominal
  Future<void> _terapkanPemasukanAnggaran({
    required String detailAnggaranId,
    required int nominal,
  }) async {

    debugPrint("=== MASUK _terapkanPemasukanAnggaran ===");
    debugPrint("DETAIL ID = $detailAnggaranId");
    debugPrint("NOMINAL = $nominal");

    final detail = await supabase
        .from('detail_anggaran')
        .select('nominal_dialokasikan, anggaran_id')
        .eq('id', detailAnggaranId)
        .single();

    debugPrint("DETAIL DB = $detail");

    final nominalDialokasikan = detail['nominal_dialokasikan'] as int;
    final anggaranId = detail['anggaran_id'] as String;

    debugPrint("ANGGARAN ID = $anggaranId");
    debugPrint("NOMINAL DIALOKASIKAN SEBELUM = $nominalDialokasikan");

    await supabase.from('detail_anggaran').update({
      'nominal_dialokasikan': nominalDialokasikan + nominal,
    }).eq('id', detailAnggaranId);

    debugPrint("UPDATE DETAIL BERHASIL");

    final anggaran = await supabase
        .from('anggaran')
        .select('total_anggaran, sisa_total_anggaran')
        .eq('id', anggaranId)
        .single();
    debugPrint("ANGGARAN SEBELUM = $anggaran");

    final totalAnggaran = anggaran['total_anggaran'] as int;
    final sisaTotal = anggaran['sisa_total_anggaran'] as int;
    await supabase.from('anggaran').update({
      'total_anggaran': totalAnggaran + nominal,
      'sisa_total_anggaran': sisaTotal + nominal,
    }).eq('id', anggaranId);
    debugPrint("UPDATE ANGGARAN BERHASIL");
  }

  /// Rollback semua efek dari sebuah transaksi (kebalikan dari terapkan).
  /// Dipanggil sebelum update atau hapus transaksi.
  Future<void> _rollback({
    required String jenisTransaksi,
    required int nominal,
    String? detailAnggaranId,
    String? tabunganId,
  }) async {
    if (jenisTransaksi == 'pengeluaran' && detailAnggaranId != null) {
      // Kebalikan pengeluaran:
      // - detail_anggaran.nominal_terpakai -= nominal
      // - anggaran.sisa_total_anggaran     += nominal
      final detail = await supabase
          .from('detail_anggaran')
          .select('nominal_terpakai, anggaran_id')
          .eq('id', detailAnggaranId)
          .single();

      final nominalTerpakai = detail['nominal_terpakai'] as int;
      final anggaranId = detail['anggaran_id'] as String;

      await supabase.from('detail_anggaran').update({
        'nominal_terpakai': nominalTerpakai - nominal,
      }).eq('id', detailAnggaranId);

      final anggaran = await supabase
          .from('anggaran')
          .select('sisa_total_anggaran')
          .eq('id', anggaranId)
          .single();

      final sisaTotal = anggaran['sisa_total_anggaran'] as int;

      await supabase.from('anggaran').update({
        'sisa_total_anggaran': sisaTotal + nominal,
      }).eq('id', anggaranId);

    } else if (jenisTransaksi == 'pemasukan') {
      if (tabunganId != null) {
        // Kebalikan pemasukan ke tabungan:
        // - tabungan.saldo_saat_ini -= nominal
        final tabungan = await supabase
            .from('tabungan')
            .select('saldo')
            .eq('id', tabunganId)
            .single();

        final saldoSaatIni = tabungan['saldo'] as int;

        await supabase.from('tabungan').update({
          'saldo': saldoSaatIni - nominal,
        }).eq('id', tabunganId);

      } else if (detailAnggaranId != null) {
        // Kebalikan pemasukan ke anggaran:
        // - detail_anggaran.nominal_dialokasikan -= nominal
        // - anggaran.total_anggaran              -= nominal
        // - anggaran.sisa_total_anggaran         -= nominal
        final detail = await supabase
            .from('detail_anggaran')
            .select('nominal_dialokasikan, anggaran_id')
            .eq('id', detailAnggaranId)
            .single();

        final nominalDialokasikan = detail['nominal_dialokasikan'] as int;
        final anggaranId = detail['anggaran_id'] as String;

        await supabase.from('detail_anggaran').update({
          'nominal_dialokasikan': nominalDialokasikan - nominal,
        }).eq('id', detailAnggaranId);

        final anggaran = await supabase
            .from('anggaran')
            .select('total_anggaran, sisa_total_anggaran')
            .eq('id', anggaranId)
            .single();

        final totalAnggaran = anggaran['total_anggaran'] as int;
        final sisaTotal = anggaran['sisa_total_anggaran'] as int;

        await supabase.from('anggaran').update({
          'total_anggaran': totalAnggaran - nominal,
          'sisa_total_anggaran': sisaTotal - nominal,
        }).eq('id', anggaranId);
      }
    }
  }


}