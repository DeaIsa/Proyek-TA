import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class DetailAnggaranService {
  final supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> cariKategoriAI(
    String kategori,
    String jenis,
  ) async { 
    final data = await supabase
        .from('detail_anggaran')
        .select()
        .eq('nama_kategori', kategori)
        .eq('jenis_kategori', jenis)
        .limit(1);

    if (data.isEmpty) {
      return null;
    }

    return data.first;
  }
   Future<List<Map<String, dynamic>>> getDetailAnggaran() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final anggaranList = await supabase
        .from('anggaran')
        .select('id')
        .eq('user_id', user.id);

    if (anggaranList.isEmpty) return [];

    final List<dynamic> anggaranIds =
        anggaranList.map((e) => e['id']).toList();

    final response = await supabase
        .from('detail_anggaran')
        .select()
        .filter('anggaran_id', 'in', anggaranIds)
        .order('nama_kategori');

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  Future<List<Map<String, dynamic>>> getRiwayatPemasukan(
      String detailAnggaranId) async {

    debugPrint("DETAIL ANGGARAN ID = $detailAnggaranId");

    final response = await supabase
        .from('transaksi')
        .select('''
          id,
          judul_transaksi,
          nominal,
          tanggal_transaksi,
          created_at
        ''')
        .eq('detail_anggaran_id', detailAnggaranId)
        .eq('jenis_transaksi', 'pemasukan')
        .order('tanggal_transaksi', ascending: false);

    debugPrint("JUMLAH RIWAYAT = ${response.length}");
    debugPrint(response.toString());

    return List<Map<String, dynamic>>.from(response);
  }
}