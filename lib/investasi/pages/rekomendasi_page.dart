import 'package:flutter/material.dart';
import 'package:genzfin/investasi/models/risk_profile_theme.dart';

/// Data produk rekomendasi per profil risiko.
class _ProdukRekomendasi {
  final String nama;
  final String deskripsi;
  final String expectedReturn;
  final String risikoLevel;
  final String cocokUntuk;
  final IconData icon;
  final Color iconColor;

  const _ProdukRekomendasi({
    required this.nama,
    required this.deskripsi,
    required this.expectedReturn,
    required this.risikoLevel,
    required this.cocokUntuk,
    required this.icon,
    required this.iconColor,
  });
}

const Map<String, List<_ProdukRekomendasi>> _rekomendasiPerProfil = {
  'Konservatif': [
    _ProdukRekomendasi(
      nama: 'Deposito',
      deskripsi:
      'Simpanan berjangka di bank dengan bunga tetap. Aman, dijamin LPS, cocok untuk pemula yang ingin nilai uang terjaga.',
      expectedReturn: '4% – 6% / tahun',
      risikoLevel: 'Sangat Rendah',
      cocokUntuk: 'Tujuan jangka pendek (< 1 tahun)',
      icon: Icons.account_balance_rounded,
      iconColor: Color(0xFF1565C0),
    ),
    _ProdukRekomendasi(
      nama: 'Obligasi Pemerintah',
      deskripsi:
      'Surat utang yang diterbitkan pemerintah (SBN, ORI, Sukuk). Bunga tetap, risiko sangat rendah karena dijamin negara.',
      expectedReturn: '5% – 7% / tahun',
      risikoLevel: 'Rendah',
      cocokUntuk: 'Tujuan jangka menengah (1–3 tahun)',
      icon: Icons.gavel_rounded,
      iconColor: Color(0xFF2E7D32),
    ),
    _ProdukRekomendasi(
      nama: 'Reksa Dana Pasar Uang',
      deskripsi:
      'Investasi di instrumen pasar uang (deposito, SBI). Likuid, bisa dicairkan kapan saja, volatilitas sangat rendah.',
      expectedReturn: '4% – 6% / tahun',
      risikoLevel: 'Sangat Rendah',
      cocokUntuk: 'Dana darurat alternatif',
      icon: Icons.water_drop_rounded,
      iconColor: Color(0xFF0277BD),
    ),
  ],
  'Moderat': [
    _ProdukRekomendasi(
      nama: 'Reksa Dana Campuran',
      deskripsi:
      'Portofolio yang berisi kombinasi saham dan obligasi. Potensi return lebih tinggi dari obligasi, risiko lebih terjaga dibanding saham murni.',
      expectedReturn: '6% – 9% / tahun',
      risikoLevel: 'Menengah',
      cocokUntuk: 'Tujuan jangka menengah (2–5 tahun)',
      icon: Icons.pie_chart_rounded,
      iconColor: Color(0xFFEF6C00),
    ),
    _ProdukRekomendasi(
      nama: 'Reksa Dana Pendapatan Tetap',
      deskripsi:
      'Portofolio berisi obligasi korporasi & pemerintah. Lebih stabil dari reksa dana saham, return cukup kompetitif.',
      expectedReturn: '6% – 8% / tahun',
      risikoLevel: 'Rendah–Menengah',
      cocokUntuk: 'Tujuan jangka menengah (1–3 tahun)',
      icon: Icons.show_chart_rounded,
      iconColor: Color(0xFF6A1B9A),
    ),
    _ProdukRekomendasi(
      nama: 'Emas',
      deskripsi:
      'Instrumen lindung nilai (hedging) terhadap inflasi. Harga cenderung naik jangka panjang, likuiditas tinggi.',
      expectedReturn: '5% – 8% / tahun',
      risikoLevel: 'Menengah',
      cocokUntuk: 'Lindung nilai & diversifikasi',
      icon: Icons.diamond_rounded,
      iconColor: Color(0xFFF9A825),
    ),
  ],
  'Agresif': [
    _ProdukRekomendasi(
      nama: 'Saham',
      deskripsi:
      'Kepemilikan sebagian perusahaan yang terdaftar di bursa. Potensi return tinggi, tapi harga bisa fluktuasi signifikan.',
      expectedReturn: '10% – 15% / tahun',
      risikoLevel: 'Tinggi',
      cocokUntuk: 'Tujuan jangka panjang (> 5 tahun)',
      icon: Icons.candlestick_chart_rounded,
      iconColor: Color(0xFFC62828),
    ),
    _ProdukRekomendasi(
      nama: 'Reksa Dana Saham',
      deskripsi:
      'Portofolio saham yang dikelola manajer investasi profesional. Lebih terdiversifikasi dari beli saham langsung.',
      expectedReturn: '10% – 13% / tahun',
      risikoLevel: 'Tinggi',
      cocokUntuk: 'Pemula agresif yang belum mau analisis saham sendiri',
      icon: Icons.trending_up_rounded,
      iconColor: Color(0xFFAD1457),
    ),
    _ProdukRekomendasi(
      nama: 'ETF (Exchange Traded Fund)',
      deskripsi:
      'Reksa dana yang diperdagangkan di bursa seperti saham. Biaya rendah, diversifikasi otomatis, cocok untuk investor aktif.',
      expectedReturn: '10% – 14% / tahun',
      risikoLevel: 'Tinggi',
      cocokUntuk: 'Investor yang ingin diversifikasi efisien',
      icon: Icons.auto_graph_rounded,
      iconColor: Color(0xFF1565C0),
    ),
  ],
};

/// Halaman Rekomendasi Produk Investasi — statis per profil risiko.
class RekomendasiPage extends StatelessWidget {
  final String riskProfile;

  const RekomendasiPage({super.key, required this.riskProfile});

  @override
  Widget build(BuildContext context) {
    final theme = RiskProfileTheme.fromLabel(riskProfile);
    final List<_ProdukRekomendasi> list =
        _rekomendasiPerProfil[riskProfile] ??
            _rekomendasiPerProfil['Moderat']!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text('Rekomendasi Investasi',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Header profil
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.mainColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.star_rounded,
                      color: Colors.amber, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Profil Risiko: $riskProfile',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Produk yang cocok untuk Anda',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Text(
            '${list.length} Rekomendasi',
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),

          ...list.asMap().entries.map((entry) {
            final i = entry.key;
            final produk = entry.value;
            return _buildProdukCard(produk, theme, i);
          }),

          // Disclaimer
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 16, color: Colors.amber.shade800),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Rekomendasi ini bersifat edukatif dan bukan saran investasi resmi. Lakukan riset mandiri sebelum berinvestasi.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.4,
                      color: Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProdukCard(
      _ProdukRekomendasi produk, RiskProfileTheme theme, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nama produk + ikon
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: produk.iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(produk.icon, color: produk.iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      produk.nama,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Badge risiko
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.mainColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Risiko: ${produk.risikoLevel}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: theme.mainColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Deskripsi
          Text(
            produk.deskripsi,
            style: TextStyle(
              fontSize: 12.5,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 12),
          Divider(color: Colors.grey.shade100),
          const SizedBox(height: 8),

          // Info return & cocok untuk
          Row(
            children: [
              Expanded(
                child: _infoChip(
                  icon: Icons.trending_up_rounded,
                  label: 'Estimasi Return',
                  value: produk.expectedReturn,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.check_circle_outline_rounded,
                  size: 14, color: Colors.grey.shade500),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  produk.cocokUntuk,
                  style: TextStyle(
                      fontSize: 11.5, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 10, color: Colors.grey.shade500)),
            Text(value,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                )),
          ],
        ),
      ],
    );
  }
}
