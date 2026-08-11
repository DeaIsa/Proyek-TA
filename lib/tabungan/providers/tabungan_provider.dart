import 'package:flutter/material.dart';
import '../services/tabungan_service.dart';

class TabunganProvider extends ChangeNotifier {
  final TabunganService _service = TabunganService();

  List<dynamic> tabunganList = [];

  bool isLoading = false;

  Future<void> fetchTabungan() async {
    isLoading = true;
    notifyListeners();

    try {
      tabunganList = await _service.getTabungan();

      // DEBUG
      debugPrint(
        "[TabunganProvider] fetchTabungan selesai. Total: ${tabunganList.length}",
      );

      for (final t in tabunganList) {
        debugPrint(
          "[TabunganProvider] item -> "
          "nama=${t['nama_tabungan']}, "
          "jenis=${t['jenis_tabungan']}, "
          "saldo=${t['saldo']}",
        );
      }
    } catch (e) {
      debugPrint("[TabunganProvider] ERROR: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> tambahTabungan({
    required String namaTabungan,
    required int targetNominal,
    required int saldo,
    String jenisTabungan = 'biasa',
    DateTime? tanggalMulai,
    DateTime? tanggalBerakhir,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      await _service.tambahTabungan(
        namaTabungan: namaTabungan,
        targetNominal: targetNominal,
        saldo: saldo,
        jenisTabungan: jenisTabungan,
        tanggalMulai: tanggalMulai,
        tanggalBerakhir: tanggalBerakhir,
      );

      debugPrint("[TabunganProvider] tambahTabungan berhasil");

      await fetchTabungan();
    } catch (e) {
      debugPrint("[TabunganProvider] ERROR tambahTabungan: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> tambahSaldoTabungan(String tabunganId, int nominal) async {
    try {
      await _service.updateSaldoTabungan(tabunganId, nominal);
      await fetchTabungan();
    } catch (e) {
      debugPrint("[TabunganProvider] ERROR tambahSaldoTabungan: $e");
    }
  }
}