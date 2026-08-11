import 'package:genzfin/transaksi/nlp/transaksi_nlp_service.dart';
import 'package:genzfin/transaksi/nlp/slang_normalizer.dart';
import 'package:genzfin/transaksi/services/stopwords_service.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_kategori.dart';
import 'package:flutter/widgets.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SlangNormalizer.loadKamus();
  await StopwordService.loadStopwords();
  await EkstrakKategori.load();

  final inputs = [
    "hari ini dapat komisi 300.000",
    "dapat fee 50 ribu",
    "menerima honor 150000",
    "beli sayuran 15.000"
  ];

  for (var text in inputs) {
    final res = TransaksiNlpService.proses(text);
    print("Input: $text");
    print("Judul: ${res.judul}");
    print("Jenis: ${res.kategori.jenisTransaksi}");
    print("Nominal: ${res.nominal}");
    print("---");
  }
}
