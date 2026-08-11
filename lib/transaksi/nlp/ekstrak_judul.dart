import 'package:genzfin/transaksi/nlp/ekstrak_nominal.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_tanggal.dart';
import 'package:genzfin/transaksi/nlp/slang_normalizer.dart';
import 'package:genzfin/transaksi/services/stopwords_service.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_kategori.dart';

class EkstrakJudul {
  static const int _maksKata = 4;

  static const Set<String> _kataKerja = {
    "beli",
    "membeli",
    "beliin",
    "bayar",
    "membayar",
    "bayarin",
    "isi",
    "mengisi",
    "topup",
    "top",
    "keluar",
    "dapat",
    "mendapat",
    "menerima",
    "terima",
    "dapet",
  };

  static const Set<String> _kataPengisi = {
    "aduh",
    "habis",
    "gara",
    "akibat",
    "karena",
    "sebab",
    "soalnya",
    "buat",
    "rupiah",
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
    // [BARU] Coba cari di kamus NLP terlebih dahulu
    final kategoriMatch = EkstrakKategori.ekstrak(text);
    if (kategoriMatch.objek != null && kategoriMatch.objek!.isNotEmpty) {
      return kategoriMatch.objek!
          .split(' ')
          .map((w) => w.substring(0, 1).toUpperCase() + w.substring(1))
          .join(' ');
    }

    var lower = SlangNormalizer.normalize(
      text.toLowerCase(),
    );

    lower = StopwordService.remove(lower);

    final nominalMentah = EkstrakNominal.cariFrasaMentah(lower);
    if (nominalMentah != null && nominalMentah.isNotEmpty) {
      lower = lower.replaceFirst(nominalMentah, ' ');
    }

    final tanggalMentah = EkstrakTanggal.cariFrasaMentah(lower);
    if (tanggalMentah != null && tanggalMentah.isNotEmpty) {
      lower = lower.replaceFirst(tanggalMentah, ' ');
    }

    final dibersihkan = lower.replaceAll('-', ' ').replaceAll(
          RegExp(r'[^a-z\s]'),
          ' ',
        );

    final tokens = dibersihkan
        .split(RegExp(r'\s+'))
        .where((t) => t.trim().isNotEmpty)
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

    final dipilih = tersisa.length > 4 ? tersisa.sublist(0, 4) : tersisa;

    return dipilih.map(_kapital).join(' ');
  }

  static String _kapital(String kata) {
    if (kata.isEmpty) return kata;

    return kata[0].toUpperCase() +
        kata.substring(1);
  }
}