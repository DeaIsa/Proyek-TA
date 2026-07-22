import 'package:flutter/material.dart';
import '../models/transaksi_model.dart';
import '../services/transaksi_service.dart';

class TransaksiProvider extends ChangeNotifier {
  final TransaksiService _service = TransaksiService();
  bool isLoading = false;
  List<TransaksiModel> transaksiList = [];

  // ─────────────────────────────────────────────────────────────────────────
  // GET TRANSAKSI
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> getTransaksi() async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await _service.getTransaksi();
      transaksiList = response
          .map((e) => TransaksiModel.fromJson(e))
          .toList();
    } catch (e) {
      debugPrint('getTransaksi error: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAMBAH TRANSAKSI
  //
  // jenisTransaksi : "pemasukan" | "pengeluaran"
  // detailAnggaranId : wajib jika pengeluaran atau pemasukan ke anggaran
  // tabunganId       : wajib jika pemasukan ke tabungan
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> tambahTransaksi({
    required String jenisTransaksi,
    required String judulTransaksi,
    required int nominal,
    required DateTime tanggalTransaksi,
    String? detailAnggaranId,
    String? tabunganId,
    String? keterangan,
    String sumberInput = 'manual',
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      await _service.tambahTransaksi(
        jenisTransaksi: jenisTransaksi,
        judulTransaksi: judulTransaksi,
        nominal: nominal,
        tanggalTransaksi: tanggalTransaksi,
        detailAnggaranId: detailAnggaranId,
        tabunganId: tabunganId,
        keterangan: keterangan,
        sumberInput: sumberInput,
      );
      final response = await _service.getTransaksi();
transaksiList = response
    .map((e) => TransaksiModel.fromJson(e))
    .toList();

notifyListeners();
    } catch (e) {
      debugPrint('tambahTransaksi error: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // UPDATE TRANSAKSI
  //
  // Rollback data lama ditangani sepenuhnya oleh service (fetch → rollback →
  // update row → terapkan baru), sehingga provider hanya perlu meneruskan
  // data BARU yang diinginkan.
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
    isLoading = true;
    notifyListeners();

    try {
      await _service.updateTransaksi(
        id: id,
        jenisTransaksiBaru: jenisTransaksiBaru,
        judulTransaksi: judulTransaksi,
        nominalBaru: nominalBaru,
        tanggalTransaksi: tanggalTransaksi,
        detailAnggaranIdBaru: detailAnggaranIdBaru,
        tabunganIdBaru: tabunganIdBaru,
        keterangan: keterangan,
      );
      await getTransaksi();
    } catch (e) {
      debugPrint('updateTransaksi error: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HAPUS TRANSAKSI
  //
  // Rollback seluruh efek ke anggaran/tabungan ditangani oleh service
  // sebelum delete dilakukan.
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> hapusTransaksi(String transaksiId) async {
    isLoading = true;
    notifyListeners();

    try {
      await _service.hapusTransaksi(transaksiId);
      await getTransaksi();
    } catch (e) {
      debugPrint('hapusTransaksi error: $e');
    }

    isLoading = false;
    notifyListeners();
  }
}