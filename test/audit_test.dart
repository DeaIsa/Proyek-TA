import 'package:flutter_test/flutter_test.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_tanggal.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_nominal.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_judul.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_kategori.dart';
import 'package:genzfin/transaksi/nlp/slang_normalizer.dart';
import 'package:genzfin/transaksi/services/stopwords_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Audit Dependency NLP', () async {
    await StopwordService.loadStopwords();
    await SlangNormalizer.loadKamus();
    await EkstrakKategori.load();
    
    final kalimat = "isi bensin 100 ribu tadi pagi";
    print("1. Output setelah Speech-to-Text: $kalimat");
    
    // Simulasikan Normalizer Step 1 (sebelum stopword)
    var step1 = kalimat.toLowerCase().trim();
    step1 = step1.replaceAll("gue", "saya");
    step1 = step1.replaceAll("gua", "saya");
    step1 = step1.replaceAll("gw", "saya");
    step1 = step1.replaceAll("ngopi", "kopi");
    step1 = step1.replaceAll("top up", "topup");
    final s1_sebelum_slang = step1;
    final step2 = SlangNormalizer.normalize(step1);
    
    print("2. Output setelah Normalizer (sebelum Stopword): $step2");
    
    // Simulasikan Normalizer Step 2 (setelah stopword)
    final step3 = StopwordService.remove(step2);
    
    print("3. Output setelah Stopword: $step3");
    
    print("4. Output yang diterima EkstrakNominal: $step3");
    final nominal = EkstrakNominal.ekstrak(step3);
    print("   -> Hasil Nominal: $nominal");
    
    print("5. Output yang diterima EkstrakTanggal: $step3");
    final tanggal = EkstrakTanggal.ekstrak(step3);
    print("   -> Hasil Tanggal: $tanggal");
    
    print("6. Output yang diterima Deteksi Grammar: $step3");
    
    print("7. Output yang diterima EkstrakKategori: $step3");
    final kategori = EkstrakKategori.ekstrak(step3);
    print("   -> Hasil Kategori: ${kategori.objek}");
    
    print("8. Output yang diterima EkstrakJudul: $step3");
    final judul = EkstrakJudul.proses(step3);
    print("   -> Hasil Judul: $judul");
    
  });
}
