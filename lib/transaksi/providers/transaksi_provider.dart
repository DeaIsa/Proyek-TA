import 'package:flutter/material.dart';
import '../models/transaksi_model.dart';
import '../services/transaksi_service.dart';

class TransaksiProvider extends ChangeNotifier {
  final TransaksiService _service = TransaksiService();
  bool isLoading = false;
  List<TransaksiModel> transaksiList = [];

  // ─────────────────────────────────────────────────────────────────────────
  // STATE PERIODE (Bulan & Tahun)
  // ─────────────────────────────────────────────────────────────────────────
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

  final List<int> yearList = [
    2022, 2023, 2024, 2025, 2026, 2027, 2028, 2029, 2030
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

  // ─────────────────────────────────────────────────────────────────────────
  // SUMMARY PERIODE AKTIF
  // ─────────────────────────────────────────────────────────────────────────
  int totalPemasukan = 0;
  int totalPengeluaran = 0;
  int get saldoBersih => totalPemasukan - totalPengeluaran;

  int get jumlahPemasukan =>
      transaksiList.where((t) => t.jenisTransaksi == 'pemasukan').length;

  int get jumlahPengeluaran =>
      transaksiList.where((t) => t.jenisTransaksi == 'pengeluaran').length;

  TransaksiProvider() {
    final now = DateTime.now();
    selectedMonth = monthList[now.month - 1];
    selectedYear = now.year;
    loadTransaksiByPeriode(selectedMonthIndex, selectedYear);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LOAD TRANSAKSI BERDASARKAN PERIODE
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> loadTransaksiByPeriode(int month, int year) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await _service.getTransaksiByPeriode(month, year);
      transaksiList = response;

      // Hitung ringkasan periode
      int pemasukan = 0;
      int pengeluaran = 0;

      for (final trx in transaksiList) {
        if (trx.jenisTransaksi == 'pemasukan') {
          pemasukan += trx.nominal;
        } else if (trx.jenisTransaksi == 'pengeluaran') {
          pengeluaran += trx.nominal;
        }
      }

      totalPemasukan = pemasukan;
      totalPengeluaran = pengeluaran;
    } catch (e) {
      debugPrint('loadTransaksiByPeriode error: $e');
      transaksiList = [];
      totalPemasukan = 0;
      totalPengeluaran = 0;
    }

    isLoading = false;
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // GANTI PERIODE BULAN & TAHUN
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> changeMonth(String month) async {
    selectedMonth = month;
    await loadTransaksiByPeriode(selectedMonthIndex, selectedYear);
  }

  Future<void> changeYear(int year) async {
    selectedYear = year;
    await loadTransaksiByPeriode(selectedMonthIndex, selectedYear);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // GET TRANSAKSI (Backward Compatibility)
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> getTransaksi() async {
    await loadTransaksiByPeriode(selectedMonthIndex, selectedYear);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAMBAH TRANSAKSI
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

      // Muat ulang transaksi periode yang sedang aktif
      await loadTransaksiByPeriode(selectedMonthIndex, selectedYear);
    } catch (e) {
      debugPrint('tambahTransaksi error: $e');
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // UPDATE TRANSAKSI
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
      await loadTransaksiByPeriode(selectedMonthIndex, selectedYear);
    } catch (e) {
      debugPrint('updateTransaksi error: $e');
      isLoading = false;
      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // HAPUS TRANSAKSI
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> hapusTransaksi(String transaksiId) async {
    isLoading = true;
    notifyListeners();

    try {
      await _service.hapusTransaksi(transaksiId);
      await loadTransaksiByPeriode(selectedMonthIndex, selectedYear);
    } catch (e) {
      debugPrint('hapusTransaksi error: $e');
      isLoading = false;
      notifyListeners();
    }
  }
}