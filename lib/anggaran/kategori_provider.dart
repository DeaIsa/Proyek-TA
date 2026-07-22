import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class KategoriProvider with ChangeNotifier {
  Map<String, dynamic>? detailAnggaran;
  bool loadingDetail = false;

  List<dynamic> mutasiList = [];
  bool loadingMutasi = false;

  final String baseUrl = "https://your-api.com/api";

  // GET DETAIL ANGGARAN 
  Future<void> getDetailAnggaran(int id) async {
    loadingDetail = true;
    notifyListeners();

    final url = Uri.parse("$baseUrl/anggaran/$id");

    final response =
        await http.get(url, headers: {"Authorization": "Bearer your_token"});

    if (response.statusCode == 200) {
      detailAnggaran = jsonDecode(response.body)['data'];
    }

    loadingDetail = false;
    notifyListeners();
  }

  //  GET MUTASI
  Future<void> getMutasiAnggaran(int detailId) async {
    loadingMutasi = true;
    notifyListeners();

    final url = Uri.parse("$baseUrl/anggaran/$detailId/mutasi");

    final response =
        await http.get(url, headers: {"Authorization": "Bearer your_token"});

    if (response.statusCode == 200) {
      mutasiList = jsonDecode(response.body)['data'];
    }

    loadingMutasi = false;
    notifyListeners();
  }

  //  TAMBAH SUBKATEGORI 
  Future<bool> tambahSubKategori(int anggaranId, Map<String, dynamic> data) async {
    final url = Uri.parse("$baseUrl/anggaran/$anggaranId/tambah-kategori");

    final response = await http.post(url,
        headers: {
          "Authorization": "Bearer your_token",
          "Content-Type": "application/json"
        },
        body: jsonEncode(data));

    return response.statusCode == 201;
  }
}
