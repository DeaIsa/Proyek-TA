import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://wzqdcvuwkcsiuwvwflkd.supabase.co',
    'sb_publishable_z3ugeG7IcYzoBv8StYrpLQ_OJQGR-aJ',
  );

  final resp = await supabase.from('detail_anggaran').select().limit(1);
  if (resp.isNotEmpty) {
    print('Columns in detail_anggaran: ${resp.first.keys.toList()}');
  } else {
    print('No data in detail_anggaran');
  }
}
