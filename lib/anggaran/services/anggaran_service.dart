import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/anggaran_model.dart';

class AnggaranService {
  final supabase = Supabase.instance.client;

  // GET semua anggaran
  Future<List<AnggaranModel>> getAnggaran() async {
    final user = supabase.auth.currentUser;
    final response = await supabase
        .from('anggaran')
        .select()
        .eq('user_id', user!.id)
        .order('created_at', ascending: false);
    
    print('RESPONSE ANGGARAN = $response');

    return (response as List)
             .map((item) => AnggaranModel.fromJson(item))
            .toList();
  }

  // TAMBAH anggaran
  Future<void> tambahAnggaran({
    required String namaAnggaran,
    required String alokasiId,
    required DateTime periodeAwal,
    required DateTime periodeAkhir,
    required int totalAnggaran,
  }) async {
    final user = supabase.auth.currentUser;

    await supabase.from('anggaran').insert({
      'user_id': user!.id,
      'alokasi_id': alokasiId,
      'nama_anggaran': namaAnggaran,
      'periode_awal': periodeAwal.toIso8601String(),
      'periode_akhir': periodeAkhir.toIso8601String(),
      'total_anggaran': totalAnggaran,
      'sisa_total_anggaran': totalAnggaran,
    });
  }

  // TAMBAH kategori
  Future<void> tambahKategori({
    required String anggaranId,
    required String kategori,
    required String namaKategori,
    required int nominalDialokasikan,
  }) async {
    await supabase.from('detail_anggaran').insert({
      'anggaran_id': anggaranId,
      'jenis_kategori': kategori,
      'nama_kategori': namaKategori,
      'nominal_dialokasikan': nominalDialokasikan,
      'nominal_terpakai': 0,
    });
  }

  // GET kategori
  Future<List<dynamic>> getKategori(
      String anggaranId) async {
    final response = await supabase
        .from('detail_anggaran')
        .select()
        .eq('anggaran_id', anggaranId);

    return response;
  }

  Future<Map<String, int>> getLimitAlokasi({String? alokasiId}) async {
  final userId = supabase.auth.currentUser!.id;

  String? targetAlokasiId = alokasiId;

  if (targetAlokasiId == null) {
    final alokasi = await supabase
        .from('alokasi_keuangan')
        .select('id')
        .eq('userid', userId)
        .order('createdat', ascending: false)
        .limit(1)
        .single();
    targetAlokasiId = alokasi['id'];
  }

  final detail = await supabase
      .from('detail_alokasi')
      .select('kategori, nominal')
      .eq('alokasiid', targetAlokasiId!);

  int primer = 0;
  int sekunder = 0;

  for (final item in detail) {
    if (item['kategori'] == 'anggaran_primer') {
      primer = (item['nominal'] as num).toInt();
    }

    if (item['kategori'] == 'anggaran_sekunder') {
      sekunder = (item['nominal'] as num).toInt();
    }
  }

  return {
    'primer': primer,
    'sekunder': sekunder,
  };
}
}