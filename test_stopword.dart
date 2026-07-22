
import 'dart:io';
import 'lib/transaksi/services/stopwords_service.dart';
import 'lib/transaksi/nlp/ekstrak_tanggal.dart';

void main() async {
  // Mock asset loading
  StopwordService.protectedTokens.length; // Ensure initialized
  StopwordService.stopwords.clear();
  
  // Minimal stopwords for test that typically would cause issues
  StopwordService.stopwords.addAll(['ini', 'itu', 'tadi', 'pagi', 'lalu', 'yang', 'awal', 'akhir', 'tanggal', 'kemarin']);
  
  // Simulate loadStopwords but honoring protectedTokens
  final List<String> dummyRaw = ['ini', 'itu', 'tadi', 'pagi', 'lalu', 'yang', 'awal', 'akhir', 'tanggal', 'kemarin', 'saya', 'dan', 'atau'];
  StopwordService.stopwords.clear();
  for (final line in dummyRaw) {
    if (!StopwordService.protectedTokens.contains(line)) {
      StopwordService.stopwords.add(line);
    }
  }

  final testCases = [
    'hari ini', 'kemarin', 'tadi', 'tadi pagi', 'besok', 'lusa', 
    'dua hari lalu', 'minggu lalu', 'bulan lalu', 'tahun lalu', 
    'awal bulan', 'akhir bulan', 'awal minggu', 'akhir minggu', 
    'tanggal 15', '15 juli', '15/07', '15-07'
  ];

  for (final tc in testCases) {
    final afterStopword = StopwordService.remove('isi bensin 100 ribu $tc');
    final extracted = EkstrakTanggal.ekstrak(afterStopword);
    final frasa = EkstrakTanggal.cariFrasaMentah(afterStopword);
    print('Test: $tc -> After SW: $afterStopword -> Extracted: $extracted (Frasa: $frasa)');
  }
}
