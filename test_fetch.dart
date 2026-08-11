import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://wzqdcvuwkcsiuwvwflkd.supabase.co',
    'sb_publishable_z3ugeG7IcYzoBv8StYrpLQ_OJQGR-aJ',
  );

  try {
    final alokasiResp = await supabase
        .from('alokasi_keuangan')
        .select('id, createdat, metode')
        .eq('userid', 'aa541213-539d-463c-ba0c-d69e070a848f')
        .order('createdat', ascending: false);

    if (alokasiResp.isEmpty) return;
    
    final alokasiIds = alokasiResp.map((e) => e['id']).toList();
    
    final detailResp = await supabase
        .from('detail_alokasi')
        .select('alokasiid, nominal')
        .eq('kategori', 'tabungan')
        .inFilter('alokasiid', alokasiIds);

    List<Map<String, dynamic>> result = [];
    for (var a in alokasiResp) {
      final detail = (detailResp as List).firstWhere(
        (d) => d['alokasiid'] == a['id'], 
        orElse: () => null
      );
      if (detail != null) {
        result.add({
          'created_at': a['createdat'],
          'nominal': detail['nominal'],
          'metode': a['metode'] ?? '-'
        });
      }
    }
    print('Result length: ${result.length}');
  } catch (e, stack) {
    print('Error caught: $e\n$stack');
  }
}
