import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://wzqdcvuwkcsiuwvwflkd.supabase.co',
    'sb_publishable_z3ugeG7IcYzoBv8StYrpLQ_OJQGR-aJ',
  );

  // Instead of querying data, try an insert with the columns to see if it fails
  try {
    await supabase.from('detail_anggaran').insert({
      'anggaran_id': '00000000-0000-0000-0000-000000000000',
      'jenis_kategori': 'primer',
      'nama_kategori': 'test_cols',
      'nominal_dialokasikan': 1,
      'nominal_terpakai': 0,
      'periode_awal': DateTime.now().toIso8601String(),
      'periode_akhir': DateTime.now().toIso8601String()
    });
    print('Insert with periode_awal and periode_akhir succeeded or failed with FK error.');
  } catch (e) {
    print('Insert failed: $e');
  }
}
