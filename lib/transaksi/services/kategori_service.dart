import 'package:supabase_flutter/supabase_flutter.dart';

class KategoriService {
  final supabase = Supabase.instance.client;

  Future<Map<String, dynamic>?> cariKategori(
    String namaKategori,
  ) async {

    final response = await supabase
        .from('detail_anggaran')
        .select()
        .ilike(
          'nama_kategori',
          namaKategori,
        )
        .limit(1);

    if (response.isEmpty) {
      return null;
    }

    return response.first;
  }

  Future<List<Map<String, dynamic>>> getKategoriUser() async {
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
    return List<Map<String, dynamic>>.from(response);
  }
}