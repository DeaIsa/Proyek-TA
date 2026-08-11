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

  final res = TransaksiNlpService.proses("hari ini dapat komisi 300.000");
  print("Judul final: ${res.judul}");
  print("Nominal final: ${res.nominal}");
  print("Kategori final: ${res.kategori.jenisTransaksi}");
}
