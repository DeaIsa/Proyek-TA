import '../nlp/ekstrak_judul.dart';
import '../nlp/ekstrak_nominal.dart';
import '../nlp/ekstrak_tanggal.dart';

class HasilParsingTransaksi {
  final String judul;
  final int? nominal;
  final DateTime tanggal;
  final bool dariParserLokal;

  HasilParsingTransaksi({
    required this.judul,
    required this.nominal,
    required this.tanggal,
    required this.dariParserLokal,
  });
}

class TransaksiParserService {
  TransaksiParserService._();

  static Future<HasilParsingTransaksi> parse(
    String teksVoice, {
    required Future<HasilParsingTransaksi> Function(String teks)
        fallbackGemini,
  }) async {
    final lower = teksVoice.toLowerCase();

    final nominal = EkstrakNominal.ekstrak(lower);
    final tanggal = EkstrakTanggal.ekstrak(lower) ?? DateTime.now();
    final judul = EkstrakJudul.proses(teksVoice);

    print("========== NLP LOCAL ==========");
    print("Input      : $teksVoice");
    print("Judul      : $judul");
    print("Nominal    : $nominal");
    print("Tanggal    : $tanggal");
    print("===============================");

   final parserLokalBerhasil = nominal != null && nominal > 0;

    if (parserLokalBerhasil) {
      return HasilParsingTransaksi(
        judul: judul,
        nominal: nominal,
        tanggal: tanggal,
        dariParserLokal: true,
      );
    }

    return await fallbackGemini(teksVoice);
  }
}