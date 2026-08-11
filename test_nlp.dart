import 'package:genzfin/transaksi/nlp/ekstrak_nominal.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_judul.dart';
import 'package:genzfin/transaksi/nlp/ekstrak_kategori.dart';
import 'package:genzfin/transaksi/nlp/transaksi_nlp_service.dart';

void main() {
  print("Nominal: ${EkstrakNominal.ekstrak('hari ini dapat komisi 300.000')}");
  print("Judul: ${EkstrakJudul.proses('hari ini dapat komisi 300.000')}");
  print("Kategori: ${EkstrakKategori.ekstrak('hari ini dapat komisi 300.000')?.jenisTransaksi}");
  
  final res = TransaksiNlpService.proses('hari ini dapat komisi 300.000');
  print("Judul final: ${res.judul}");
  print("Nominal final: ${res.nominal}");
  print("Kategori final: ${res.kategori.jenisTransaksi}");
}
