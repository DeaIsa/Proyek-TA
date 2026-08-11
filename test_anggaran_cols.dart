import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://wzqdcvuwkcsiuwvwflkd.supabase.co',
    'sb_publishable_z3ugeG7IcYzoBv8StYrpLQ_OJQGR-aJ',
  );

  final resp = await supabase.from('anggaran').select().limit(5);
  for(var r in resp) {
    print(r);
  }
}
