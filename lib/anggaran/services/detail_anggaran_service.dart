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
        .select('id, nama_anggaran')
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    if (anggaranList.isEmpty) return [];

    // Filter hanya ambil anggaran yang aktif (terbaru) per kategori
    Map<String, String> activeAnggaranMap = {};
    for (var a in anggaranList) {
      String nama = a['nama_anggaran'].toString().toLowerCase();
      if (!activeAnggaranMap.containsKey(nama)) {
        activeAnggaranMap[nama] = a['id'];
      }
    }

    final List<String> activeAnggaranIds = activeAnggaranMap.values.toList();

    if (activeAnggaranIds.isEmpty) return [];

    final response = await supabase
        .from('detail_anggaran')
        .select()
        .filter('anggaran_id', 'in', activeAnggaranIds)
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