import 'package:genzfin/transaksi/nlp/slang_normalizer.dart';
import 'package:genzfin/transaksi/services/stopwords_service.dart';

class Normalizer {
  static String normalize(String text) {
    text = text.toLowerCase().trim();

    // Normalisasi sederhana
    text = text.replaceAll("gue", "saya");
    text = text.replaceAll("gua", "saya");
    text = text.replaceAll("gw", "saya");
    text = text.replaceAll("ngopi", "kopi");
    text = text.replaceAll("top up", "topup");

    // Normalisasi slang dari kamus
    text = SlangNormalizer.normalize(text);

    // Hapus stopword
    text = StopwordService.remove(text);

    return text;
  }
}