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
    return List<Map<String, dynamic>>.from(response);
  }
}