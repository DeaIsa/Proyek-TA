import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Audit Database Supabase Anggaran & Detail Anggaran', () async {
    final supabase = SupabaseClient(
      'https://wzqdcvuwkcsiuwvwflkd.supabase.co',
      'sb_publishable_z3ugeG7IcYzoBv8StYrpLQ_OJQGR-aJ',
    );

    print("\n=== 1. QUERY TABEL ANGGARAN ===");
    final anggaranResp = await supabase
        .from('anggaran')
        .select('*')
        .order('created_at', ascending: false);
    print("Jumlah record di anggaran: ${anggaranResp.length}");
    for (var row in anggaranResp) {
      print(jsonEncode(row));
    }

    print("\n=== 2. QUERY TABEL DETAIL_ANGGARAN (PERIODE AGUSTUS 2026: < 2026-09-01 & >= 2026-08-01) ===");
    final detailAgustusResp = await supabase
        .from('detail_anggaran')
        .select('*')
        .lt('periode_awal', '2026-09-01')
        .gte('periode_berakhir', '2026-08-01')
        .order('periode_awal', ascending: false);
    print("Jumlah record detail_anggaran Agustus 2026: ${detailAgustusResp.length}");
    for (var row in detailAgustusResp) {
      print(jsonEncode(row));
    }

    print("\n=== 3. QUERY SEMUA DETAIL_ANGGARAN ===");
    final allDetailResp = await supabase
        .from('detail_anggaran')
        .select('*')
        .order('periode_awal', ascending: false);
    print("Jumlah total record detail_anggaran: ${allDetailResp.length}");
    for (var row in allDetailResp) {
      print(jsonEncode(row));
    }

    print("\n=== 4. QUERY TABEL ALOKASI_KEUANGAN & DETAIL_ALOKASI ===");
    final alokasiResp = await supabase
        .from('alokasi_keuangan')
        .select('*')
        .order('createdat', ascending: false);
    print("Jumlah alokasi_keuangan: ${alokasiResp.length}");
    for (var row in alokasiResp) {
      print(jsonEncode(row));
    }

    final detailAlokasiResp = await supabase
        .from('detail_alokasi')
        .select('*');
    print("Jumlah detail_alokasi: ${detailAlokasiResp.length}");
    for (var row in detailAlokasiResp) {
      print(jsonEncode(row));
    }

    print("\n=== 5. QUERY TRANSAKSI ROLLOVER ===");
    final transaksiResp = await supabase
        .from('transaksi')
        .select('*')
        .ilike('judul_transaksi', '%rollover%');
    print("Jumlah transaksi rollover: ${transaksiResp.length}");
    for (var row in transaksiResp) {
      print(jsonEncode(row));
    }
  });
}
