import 'package:genzfin/transaksi/nlp/ekstrak_judul.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_nominal.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_tanggal.dart';
import 'package:genzfin/transaksi/nlp/hasil_nlp.dart';
import 'package:genzfin/transaksi/nlp/normalizer.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_kategori.dart';

class TransaksiNlpService {
  static HasilNlp proses(String text) {
    final normal = Normalizer.normalize(text);

    print("==== TEST NOMINAL ====");
    print(EkstrakNominal.ekstrak("dua juta lima ratus ribu"));
    print(EkstrakNominal.ekstrak("seratus lima puluh ribu"));
    print(EkstrakNominal.ekstrak("dua ratus lima puluh ribu"));
    print(EkstrakNominal.ekstrak("satu juta dua ratus lima puluh ribu"));
    print("======================");

    final nominal = EkstrakNominal.ekstrak(normal);
    final tanggal = EkstrakTanggal.ekstrak(normal);
    final judul = EkstrakJudul.proses(normal);
    final kategori = EkstrakKategori.ekstrak(normal);

    return HasilNlp(
      judul: judul,
      nominal: nominal ?? 0,
      tanggal: tanggal,
      kategori: kategori,
      dariParserLokal: (nominal ?? 0) > 0,
    );
  }
}