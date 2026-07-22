import 'package:flutter/material.dart';

// =============================================
// PRODUK REKOMENDASI
// =============================================
class ProdukRekomendasi {
  final String nama;
  final String deskripsi;
  final String tingkatRisiko;
  final String potensiReturn;
  final IconData icon;
  final Color iconColor;

  const ProdukRekomendasi({
    required this.nama,
    required this.deskripsi,
    required this.tingkatRisiko,
    required this.potensiReturn,
    required this.icon,
    required this.iconColor,
  });

  static List<ProdukRekomendasi> forProfile(String riskProfile) {
    switch (riskProfile) {
      case 'Konservatif':
        return const [
          ProdukRekomendasi(
            nama: 'Obligasi',
            deskripsi: 'Pendapatan tetap dengan risiko rendah',
            tingkatRisiko: 'Rendah',
            potensiReturn: '3% - 6%',
            icon: Icons.percent_rounded,
            iconColor: Color(0xFF0A6847),
          ),
          ProdukRekomendasi(
            nama: 'Reksa Dana Pasar Uang',
            deskripsi: 'Likuiditas tinggi, cocok dana darurat',
            tingkatRisiko: 'Rendah',
            potensiReturn: '2% - 5%',
            icon: Icons.savings_rounded,
            iconColor: Color(0xFF2E7D32),
          ),
          ProdukRekomendasi(
            nama: 'Emas Digital',
            deskripsi: 'Lindung nilai jangka panjang',
            tingkatRisiko: 'Rendah - Sedang',
            potensiReturn: '4% - 7%',
            icon: Icons.workspace_premium_rounded,
            iconColor: Color(0xFFC9A227),
          ),
        ];
      case 'Agresif':
        return const [
          ProdukRekomendasi(
            nama: 'Saham',
            deskripsi: 'Potensi pertumbuhan tinggi jangka panjang',
            tingkatRisiko: 'Tinggi',
            potensiReturn: '10% - 20%',
            icon: Icons.show_chart_rounded,
            iconColor: Color(0xFFC0392B),
          ),
          ProdukRekomendasi(
            nama: 'Reksa Dana Saham',
            deskripsi: 'Diversifikasi saham dengan fokus pertumbuhan',
            tingkatRisiko: 'Tinggi',
            potensiReturn: '8% - 18%',
            icon: Icons.trending_up_rounded,
            iconColor: Color(0xFFD35400),
          ),
          ProdukRekomendasi(
            nama: 'Aset Kripto',
            deskripsi: 'Volatilitas tinggi, potensi cuan besar',
            tingkatRisiko: 'Sangat Tinggi',
            potensiReturn: '> 20%',
            icon: Icons.currency_bitcoin_rounded,
            iconColor: Color(0xFFB8860B),
          ),
        ];
      case 'Moderat':
      default:
        return const [
          ProdukRekomendasi(
            nama: 'ETF',
            deskripsi: 'Diversifikasi mudah dengan biaya rendah',
            tingkatRisiko: 'Sedang',
            potensiReturn: '7% - 12%',
            icon: Icons.bar_chart_rounded,
            iconColor: Color(0xFF0A6847),
          ),
          ProdukRekomendasi(
            nama: 'Reksa Dana Campuran',
            deskripsi: 'Cocok untuk pertumbuhan dengan risiko seimbang',
            tingkatRisiko: 'Sedang',
            potensiReturn: '6% - 10%',
            icon: Icons.pie_chart_rounded,
            iconColor: Color(0xFFE67E22),
          ),
          ProdukRekomendasi(
            nama: 'Obligasi',
            deskripsi: 'Pendapatan tetap dengan risiko rendah',
            tingkatRisiko: 'Rendah - Sedang',
            potensiReturn: '3% - 6%',
            icon: Icons.percent_rounded,
            iconColor: Color(0xFF7F8C8D),
          ),
        ];
    }
  }
}
