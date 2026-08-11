import 'package:flutter_test/flutter_test.dart';
import 'package:genzfin/transaksi/nlp/transaksi_nlp_service.dart';
import 'package:genzfin/transaksi/nlp/slang_normalizer.dart';
import 'package:genzfin/transaksi/services/stopwords_service.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_kategori.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await SlangNormalizer.loadKamus();
    await StopwordService.loadStopwords();
    await EkstrakKategori.load();
  });

  test('NLP Auto Test', () {
    final pengeluaran = [
      "tadi membeli nasi goreng dua puluh ribu",
      "hari ini membayar listrik seratus lima puluh ribu",
      "tadi mengisi bensin lima puluh ribu",
      "pagi ini membeli kopi tiga puluh ribu",
      "siang tadi membeli makan siang dua puluh lima ribu",
      "hari ini membayar internet tiga ratus ribu",
      "tadi membeli obat tujuh puluh ribu",
      "tadi membayar parkir lima ribu",
      "sore tadi membeli sayur lima belas ribu",
      "bulan ini membayar kuliah satu juta rupiah",
    ];

    final pemasukan = [
      "hari ini menerima gaji dua juta lima ratus ribu",
      "tadi menerima bonus lima ratus ribu",
      "kemarin menerima uang lembur dua ratus ribu",
      "tadi menerima transfer ayah satu juta rupiah",
      "hari ini menerima penjualan online tiga ratus ribu",
      "tadi menerima refund belanja seratus ribu",
      "minggu ini menerima honor freelance tujuh ratus ribu",
      "bulan ini menerima beasiswa satu juta lima ratus ribu",
      "tadi menerima hadiah dua ratus lima puluh ribu",
      "hari ini menerima bunga tabungan lima puluh ribu",
    ];

    print("=== PENGELUARAN ===");
    for (var t in pengeluaran) {
      final res = TransaksiNlpService.proses(t);
      print("${res.kategori.jenisTransaksi}|${res.nominal}|${res.judul}");
    }

    print("=== PEMASUKAN ===");
    for (var t in pemasukan) {
      final res = TransaksiNlpService.proses(t);
      print("${res.kategori.jenisTransaksi}|${res.nominal}|${res.judul}");
    }
  });
}
