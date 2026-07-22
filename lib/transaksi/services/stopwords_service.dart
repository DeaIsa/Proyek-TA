import 'package:flutter/services.dart';

class StopwordService {
  static final Set<String> stopwords = {};
  
  static final Set<String> protectedTokens = {
    'ini', 'itu', 'lalu', 'tadi', 'yang'
  };

  static Future<void> loadStopwords() async {
    print("LOAD STOPWORDS...");

    stopwords.clear();

    final raw = await rootBundle.loadString(
      'assets/kamus/stopwords_id_satya.txt',
    );

    final lines = raw.split('\n');

    for (final line in lines) {
      final kata = line.trim().toLowerCase();

      if (kata.isNotEmpty && !protectedTokens.contains(kata)) {
        stopwords.add(kata);
      }
    }

    print(
      "STOPWORDS TERLOAD = ${stopwords.length}",
    );
  }

  static String remove(String text) {
    final words =
        text.toLowerCase().split(RegExp(r'\s+'));

    final hasil = words.where((word) {
      return !stopwords.contains(word);
    }).toList();

    return hasil.join(" ");
  }
}