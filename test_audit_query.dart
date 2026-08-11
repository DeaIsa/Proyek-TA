import 'dart:convert';
import 'package:supabase/supabase.dart';

Future<void> main() async {
  final supabase = SupabaseClient(
    'https://wzqdcvuwkcsiuwvwflkd.supabase.co',
    'sb_publishable_z3ugeG7IcYzoBv8StYrpLQ_OJQGR-aJ',
  );

  print('=== 1. TABEL ANGGARAN (created_at >= 2026-08-01) ===');
  try {
    final res1 = await supabase
        .from('anggaran')
        .select('*')
        .gte('created_at', '2026-08-01')
        .order('created_at', ascending: false);
    print('Jumlah row: ${res1.length}');
    for (var r in res1) {
      print(jsonEncode(r));
    }
  } catch (e) {
    print('Error query anggaran >= 2026-08-01: $e');
  }

  print('\n=== 1b. SEMUA RECORD TABEL ANGGARAN ===');
  try {
    final resAll = await supabase
        .from('anggaran')
        .select('*')
        .order('created_at', ascending: false);
    print('Jumlah row total anggaran: ${resAll.length}');
    for (var r in resAll) {
      print(jsonEncode(r));
    }
  } catch (e) {
    print('Error query all anggaran: $e');
  }

  print('\n=== 2. TABEL DETAIL_ANGGARAN (periode_awal < 2026-09-01 AND periode_berakhir >= 2026-08-01) ===');
  try {
    final res2 = await supabase
        .from('detail_anggaran')
        .select('*')
        .lt('periode_awal', '2026-09-01')
        .gte('periode_berakhir', '2026-08-01')
        .order('periode_awal', ascending: false);
    print('Jumlah row: ${res2.length}');
    for (var r in res2) {
      print(jsonEncode(r));
    }
  } catch (e) {
    print('Error query detail_anggaran (periode_berakhir): $e');
    try {
      final res2Fallback = await supabase
          .from('detail_anggaran')
          .select('*')
          .lt('periode_awal', '2026-09-01')
          .gte('periode_akhir', '2026-08-01')
          .order('periode_awal', ascending: false);
      print('Fallback jumlah row (periode_akhir): ${res2Fallback.length}');
      for (var r in res2Fallback) {
        print(jsonEncode(r));
      }
    } catch (e2) {
      print('Error query detail_anggaran fallback: $e2');
    }
  }

  print('\n=== 2b. SEMUA RECORD TABEL DETAIL_ANGGARAN ===');
  try {
    final resAllDetail = await supabase
        .from('detail_anggaran')
        .select('*');
    print('Jumlah total detail_anggaran: ${resAllDetail.length}');
    for (var r in resAllDetail) {
      print(jsonEncode(r));
    }
  } catch (e) {
    print('Error query all detail_anggaran: $e');
  }

  print('\n=== 3. TABEL ALOKASI_KEUANGAN ===');
  try {
    final resAlokasi = await supabase
        .from('alokasi_keuangan')
        .select('*')
        .order('createdat', ascending: false);
    print('Jumlah alokasi_keuangan: ${resAlokasi.length}');
    for (var r in resAlokasi) {
      print(jsonEncode(r));
    }
  } catch (e) {
    print('Error query alokasi_keuangan: $e');
  }

  print('\n=== 4. TABEL TABUNGAN ===');
  try {
    final resTabungan = await supabase
        .from('tabungan')
        .select('*');
    print('Jumlah tabungan: ${resTabungan.length}');
    for (var r in resTabungan) {
      print(jsonEncode(r));
    }
  } catch (e) {
    print('Error query tabungan: $e');
  }
}
