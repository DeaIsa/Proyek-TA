import 'package:flutter_test/flutter_test.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_tanggal.dart';
import 'package:genzfin/transaksi/nlp/normalizer.dart';
import 'package:genzfin/transaksi/services/stopwords_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Test Normalizer and EkstrakTanggal', () async {
    await StopwordService.loadStopwords();
    
    final cases = [
      "kemarin beli kopi",
      "tadi beli matcha",
      "tanggal 15 beli matcha",
      "bayar spotify bulan ini",
      "isi bensin 100 ribu tadi pagi",
      "transfer 2 juta ke tabungan",
      "gaji bulan juli",
      "tabung 500 ribu",
      "beli ayam geprek tanggal 15",
      "kemarin tanggal 15 beli ayam geprek"
    ];
    
    for (final c in cases) {
      final normal = Normalizer.normalize(c);
      final tanggal = EkstrakTanggal.ekstrak(normal);
      print("'$c' -> normal: '$normal' -> tanggal: $tanggal");
    }
  });
}
