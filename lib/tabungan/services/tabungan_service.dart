import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TabunganService {
  final supabase = Supabase.instance.client;

  // ─────────────────────────────────────────────────────────────────────────
  // GET semua tabungan milik user
  // ─────────────────────────────────────────────────────────────────────────
  Future<List<dynamic>> getTabungan() async {
    final user = supabase.auth.currentUser;

    final response = await supabase
        .from('tabungan')
        .select()
        .eq('user_id', user!.id)
        .order('created_at', ascending: false);

    // DEBUG: lacak hasil fetch dari Supabase
    debugPrint('[TabunganService] user.id = ${user.id}');
    debugPrint('[TabunganService] jumlah data = ${response.length}');
    for (var item in response) {
      debugPrint('[TabunganService] row: $item');
    }

    return response;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // TAMBAH tabungan baru (Tabungan Biasa, dibuat oleh pengguna)
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> tambahTabungan({
    required String namaTabungan,
    required int targetNominal,
    required int saldo,
    String jenisTabungan = 'biasa',
    DateTime? tanggalMulai,
    DateTime? tanggalBerakhir,
  }) async {
    final user = supabase.auth.currentUser;

    await supabase.from('tabungan').insert({
      'user_id': user!.id,
      'jenis_tabungan': jenisTabungan,
      'nama_tabungan': namaTabungan,
      'saldo': saldo,
      'target_nominal': targetNominal,
      'tanggal_mulai': tanggalMulai?.toIso8601String(),
      'tanggal_berakhir': tanggalBerakhir?.toIso8601String(),
      'status': 'aktif',
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  // UPDATE Saldo Tabungan
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> updateSaldoTabungan(String tabunganId, int tambahanNominal) async {
    final response = await supabase
        .from('tabungan')
        .select('saldo')
        .eq('id', tabunganId)
        .single();
    final saldoLama = (response['saldo'] as num?)?.toInt() ?? 0;
    await supabase.from('tabungan').update({
      'saldo': saldoLama + tambahanNominal,
    }).eq('id', tabunganId);
  }
}