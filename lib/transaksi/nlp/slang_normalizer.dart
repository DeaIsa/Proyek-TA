import 'package:flutter/services.dart';

class SlangNormalizer {
  static Map<String, String> kamus = {};

  static Future<void> loadKamus() async {
    print("LOAD KAMUS...");

    kamus.clear();

    // Colloquial Indonesian Lexicon
    await _loadCsv(
      'assets/kamus/colloquial-indonesian-lexicon.csv',
    );
    
    // Kamus Alay
    await _loadCsv(
      'assets/kamus/kamus_alay.csv',
    );

    print(
      "KAMUS TERLOAD = ${kamus.length}",
    );
  }

  static Future<void> _loadCsv(
    String assetPath,
  ) async {
    print("MEMBACA : $assetPath");

    final csv = await rootBundle.loadString(
      assetPath,
    );

    final lines = csv.split('\n');

    for (int i = 1; i < lines.length; i++) {
      final row = lines[i].split(',');

      if (row.length >= 2) {
        kamus[
            row[0]
                .trim()
                .toLowerCase()] =
            row[1]
                .trim()
                .toLowerCase();
      }
    }

    print(
      "SELESAI : $assetPath",
    );
  }

  static String normalize(
    String text,
  ) {
    final words =
        text.toLowerCase().split(" ");

    final hasil =
        words.map((word) {
      return kamus[word] ?? word;
    }).toList();

    return hasil.join(" ");
  }
}