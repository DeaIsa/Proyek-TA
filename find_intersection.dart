
import 'dart:io';

void main() {
  final file = File('assets/kamus/stopwords_id_satya.txt');
  if (!file.existsSync()) {
    print('File not found!');
    return;
  }
  
  final stopwords = file.readAsLinesSync()
      .map((e) => e.trim().toLowerCase())
      .where((e) => e.isNotEmpty)
      .toSet();
      
  final parserTokens = {
    // Waktu & Tanggal
    'ini', 'itu', 'tadi', 'hari', 'bulan', 'tahun', 
    'kemarin', 'besok', 'lusa', 'minggu', 'tanggal',
    'pagi', 'siang', 'sore', 'malam', 'awal', 'akhir', 'lalu', 'yang',
    'jam', 'menit', 'detik',
    // Nama Hari
    'senin', 'selasa', 'rabu', 'kamis', 'jumat', 'sabtu',
    // Nama Bulan
    'januari', 'februari', 'maret', 'april', 'mei', 'juni',
    'juli', 'agustus', 'september', 'oktober', 'november', 'desember',
    // Nominal & Angka
    'nol', 'satu', 'dua', 'tiga', 'empat', 'lima', 'enam', 'tujuh', 'delapan', 'sembilan', 'sepuluh', 'sebelas',
    'belas', 'puluh', 'ratus', 'seratus', 'ribu', 'rb', 'k', 'juta', 'jt', 'miliar', 'milyar',
    // Slang Nominal
    'setengah', 'seribu', 'sejuta', 'seceng', 'cepek', 'gopek', 'ceban', 'gocap'
  };

  final intersection = parserTokens.intersection(stopwords);
  final discarded = parserTokens.difference(stopwords);
  
  print('INTERSECTION:');
  print(intersection.toList()..sort());
  print('\nDISCARDED:');
  print(discarded.toList()..sort());
}
