import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://wzqdcvuwkcsiuwvwflkd.supabase.co',
    'sb_publishable_z3ugeG7IcYzoBv8StYrpLQ_OJQGR-aJ',
  );

  final alokasiResp = await supabase
      .from('alokasi_keuangan')
      .select('id')
      .eq('userid', 'aa541213-539d-463c-ba0c-d69e070a848f');
  
  final alokasiIds = alokasiResp.map((e) => e['id']).toList();
  print('alokasiIds: $alokasiIds');

  final detailResp = await supabase
      .from('detail_alokasi')
      .select('alokasiid, nominal')
      .eq('kategori', 'tabungan')
      .inFilter('alokasiid', alokasiIds);
  print('detail_alokasi: ${detailResp.length} rows');
  for (var r in detailResp) {
    print(r);
  }
}
