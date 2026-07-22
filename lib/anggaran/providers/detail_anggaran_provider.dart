import 'package:flutter/material.dart';
import '../models/detail_anggaran_model.dart';
import '../services/detail_anggaran_service.dart';

class DetailAnggaranProvider extends ChangeNotifier {
  final DetailAnggaranService _service = DetailAnggaranService();

  bool isLoading = false;

  List<DetailAnggaranModel> detailAnggaranList = [];

  // GET DETAIL ANGGARAN
  Future<void> getDetailAnggaran() async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await _service.getDetailAnggaran();
      detailAnggaranList = response
          .map((e) => DetailAnggaranModel.fromJson(e))
          .toList();
    } catch (e) {
      debugPrint(e.toString());
    }

    isLoading = false;
    notifyListeners();
  }
  
  DetailAnggaranModel? getById(String id) {
    try {
      return detailAnggaranList.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }
}