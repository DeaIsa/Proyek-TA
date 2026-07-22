import 'package:genzfin/transaksi/nlp/ekstrak_nominal.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_tanggal.dart';
import 'package:genzfin/transaksi/nlp/slang_normalizer.dart';
import 'package:genzfin/transaksi/services/stopwords_service.dart';

class EkstrakJudul {
  static const int _maksKata = 4;

  static const Set<String> _kataKerja = {
    "beli",
    "membeli",
    "beliin",
    "belanja",
    "bayar",
    "membayar",
    "bayarin",
    "isi",
    "mengisi",
    "topup",
    "top",
    "keluar",
    "makan",
    "minum",
    "naik",
    "kirim",
    "transfer",
    "tf",
    "service",
    "servis",
  };

   static const Set<String> _kataPengisi = {
    "aduh",
    "habis",
    "gara", 
    "akibat",
    "karena",
    "sebab",
    "soalnya",
    "uang",
    "buat",
    // --- tambahan ---
    "adik",
    "kakak",
    "abang",
    "kak",
    "bang",
    "teman",
    "temen",
    "pacar",
    "sama",
    "punya",
    "nya",
    "nih",
    "tuh",
    "deh",
    "dong",
    "kok",
    "sih",
    "tanggal",
    "hari",
    "ini",
    "kemarin",
    "tadi",
    "besok",
    "lusa",
    "pagi",
    "siang",
    "sore",
    "malam",
    "minggu",
    "bulan",
    "tahun",
    "lalu",
    "awal",
    "akhir",
  };

  static String proses(String text) {
    var lower = SlangNormalizer.normalize(
      text.toLowerCase(),
    );

    lower = StopwordService.remove(lower);

    final nominalMentah =
        EkstrakNominal.cariFrasaMentah(lower);

    if (nominalMentah != null &&
        nominalMentah.isNotEmpty) {
      lower = lower.replaceFirst(
        nominalMentah,
        ' ',
      );
    }

    final tanggalMentah =
        EkstrakTanggal.cariFrasaMentah(lower);

    if (tanggalMentah != null &&
        tanggalMentah.isNotEmpty) {
      lower = lower.replaceFirst(
        tanggalMentah,
        ' ',
      );
    }

    final dibersihkan = lower
        .replaceAll('-', ' ')
        .replaceAll(
          RegExp(r'[^a-z\s]'),
          ' ',
        )
        .replaceAll(
          RegExp(r'\s+'),
          ' ',
        )
        .trim();

    final tokens = dibersihkan
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toList();

    final tersisa = tokens
        .where(
          (t) =>
              !_kataKerja.contains(t) &&
              !_kataPengisi.contains(t),
        )
        .toList();

      if (tersisa.isEmpty) {
      return "Transaksi";
    }

    final dipilih =
        tersisa.take(_maksKata).toList();

    return dipilih
        .map(_kapital)
        .join(' ');
  }

  static String _kapital(String kata) {
    if (kata.isEmpty) return kata;

    return kata[0].toUpperCase() +
        kata.substring(1);
  }
}