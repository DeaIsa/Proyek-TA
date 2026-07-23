import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// =============================================
// PRODUK REKOMENDASI
// Data diambil dari tabel portfolio_recommendations (dikelola admin).
// Icon & warna tetap dipetakan di kode berdasarkan asset_type,
// karena tabel tidak menyimpan info tampilan (icon/warna).
// =============================================
class ProdukRekomendasi {
  final String nama;
  final String deskripsi;
  final String tingkatRisiko;
  final String potensiReturn;
  final double? alokasiPercent;
  final IconData icon;
  final Color iconColor;

  const ProdukRekomendasi({
    required this.nama,
    required this.deskripsi,
    required this.tingkatRisiko,
    required this.potensiReturn,
    required this.icon,
    required this.iconColor,
    this.alokasiPercent,
  });

  static const Map<String, ({IconData icon, Color color})> _iconByAssetType = {
    'Deposito': (icon: Icons.account_balance_rounded, color: Color(0xFF1565C0)),
    'Obligasi': (icon: Icons.gavel_rounded, color: Color(0xFF2E7D32)),
    'Reksa Dana': (icon: Icons.pie_chart_rounded, color: Color(0xFFE67E22)),
    'Saham': (icon: Icons.show_chart_rounded, color: Color(0xFFC0392B)),
    'ETF': (icon: Icons.bar_chart_rounded, color: Color(0xFF0A6847)),
    'Emas': (icon: Icons.workspace_premium_rounded, color: Color(0xFFC9A227)),
  };

  static ({IconData icon, Color color}) _iconFor(String? assetType) {
    return _iconByAssetType[assetType] ??
        (icon: Icons.savings_rounded, color: const Color(0xFF7F8C8D));
  }

  /// Ambil daftar rekomendasi produk untuk 1 profil risiko dari Supabase.
  /// riskProfile diterima dalam format apapun (mis. 'Konservatif'),
  /// otomatis di-lowercase karena tabel menyimpan huruf kecil.
  static Future<List<ProdukRekomendasi>> fetchForProfile(
      String riskProfile) async {
    final data = await Supabase.instance.client
        .from('portfolio_recommendations')
        .select()
        .eq('risk_profile', riskProfile.toLowerCase())
        .order('allocation_percent', ascending: false);

    return (data as List).map((row) {
      final assetType = row['asset_type'] as String?;
      final iconInfo = _iconFor(assetType);
      final min = row['expected_return_min'];
      final max = row['expected_return_max'];
      final potensiReturn = (min != null && max != null)
          ? '${_fmtPersen(min)}% - ${_fmtPersen(max)}%'
          : '-';

      return ProdukRekomendasi(
        nama: row['asset_name'] as String? ?? '-',
        deskripsi: row['description'] as String? ?? '',
        tingkatRisiko: row['risk_level'] as String? ?? '-',
        potensiReturn: potensiReturn,
        alokasiPercent: (row['allocation_percent'] as num?)?.toDouble(),
        icon: iconInfo.icon,
        iconColor: iconInfo.color,
      );
    }).toList();
  }

  static String _fmtPersen(num value) {
    // Buang .0 kalau bilangan bulat, biar rapi (5 bukan 5.0)
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toString();
  }
}