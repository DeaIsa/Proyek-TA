import 'package:supabase/supabase.dart';
import 'lib/config/gemini_config.dart';

void main() async {
  final supabase = SupabaseClient(
    GeminiConfig.supabaseUrl,
    GeminiConfig.supabaseKey,
  );

  final resp = await supabase.from('detail_anggaran').select().limit(5);
  print('Data in detail_anggaran: $resp');
}
