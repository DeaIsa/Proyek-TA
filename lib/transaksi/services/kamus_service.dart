import 'dart:convert';
import 'package:flutter/services.dart';

class KamusService {
  static final Map<String, String> kamus = {};
  static Future<void> init() async {
    await _loadCsv("assets/kamus/kamus_alay.csv");
    await _loadCsv(
      "assets/kamus/colloquial-indonesian-lexicon.csv",
    );
  }

  static Future<void> _loadCsv(String path) async {
    final raw = await rootBundle.loadString(path);
    final lines = const LineSplitter().convert(raw);
    bool header = true;

    for (final line in lines) {
      if (header) {
        header = false;
        continue;
      }

      final parts = line.split(",");

      if (parts.length < 2) continue;
      final slang = parts[0].trim().toLowerCase();
      final formal = parts[1].trim().toLowerCase();
      kamus[slang] = formal;
    }
  }

  static String ubah(String text) {
    final tokens = text.toLowerCase().split(RegExp(r"\s+"));
    final hasil = tokens.map((kata) {
      return kamus[kata] ?? kata;
    }).toList();
    return hasil.join(" ");
  }
}