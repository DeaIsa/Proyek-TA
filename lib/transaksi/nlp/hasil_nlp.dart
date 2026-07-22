import 'package:genzfin/transaksi/nlp/hasil_kategori.dart';

class HasilNlp {
  final String judul;
  final int nominal;
  final DateTime? tanggal;
  final HasilKategori kategori;
  final bool dariParserLokal;

  HasilNlp({
    required this.judul,
    required this.nominal,  
    required this.tanggal,
    required this.kategori,
    required this.dariParserLokal,
  });
}