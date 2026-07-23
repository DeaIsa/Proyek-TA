import 'package:flutter/material.dart';

// =============================================
// MODUL EDUKASI
// Dibagi berdasarkan profil risiko:
// - Konservatif: fokus keamanan, instrumen aman, manajemen risiko dasar
// - Moderat    : diversifikasi, portofolio seimbang, reksa dana
// - Agresif    : saham, analisis, strategi growth jangka panjang
// =============================================
class ModulEdukasi {
  final String id;
  final String judul;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final List<MateriEdukasi> materi;
  final String? subtitle;
  final bool locked;

  const ModulEdukasi({
    required this.id,
    required this.judul,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    this.materi = const [],
    this.subtitle,
    this.locked = false,
  });

  /// Modul umum untuk user yang belum assessment (fallback)
  static List<ModulEdukasi> daftarModul() =>
      daftarModulUntukProfil('Moderat');

  /// Modul disesuaikan per profil risiko
  static List<ModulEdukasi> daftarModulUntukProfil(String profil) {
    switch (profil) {
      case 'Konservatif':
        return _modulKonservatif();
      case 'Agresif':
        return _modulAgresif();
      case 'Moderat':
      default:
        return _modulModerat();
    }
  }

  // ── KONSERVATIF ──────────────────────────────
  static List<ModulEdukasi> _modulKonservatif() => const [
    ModulEdukasi(
      id: 'k_dasar_investasi',
      judul: 'Dasar Investasi',
      icon: Icons.menu_book_rounded,
      iconColor: Color(0xFF2E7D32),
      iconBg: Color(0xFFE8F5E9),
      subtitle: 'Lanjutkan',
      materi: [
        MateriEdukasi(
          judul: 'Apa itu Investasi?',
          isi:
          'Investasi adalah menanamkan dana dengan harapan mendapat keuntungan di masa depan. Untuk profil konservatif, kuncinya adalah menjaga nilai uang sambil tetap aman.',
          inti: 'Utamakan keamanan modal, baru pertumbuhan.',
        ),
        MateriEdukasi(
          judul: 'Menabung vs Investasi',
          isi:
          'Menabung menjaga likuiditas dan keamanan. Investasi konservatif menawarkan return lebih tinggi dari tabungan biasa dengan risiko yang tetap rendah.',
          inti: 'Mulai dari instrumen paling aman: deposito dan pasar uang.',
        ),
        MateriEdukasi(
          judul: 'Bunga Majemuk',
          isi:
          'Meskipun return rendah, bunga majemuk tetap bekerja untuk profil konservatif. Rp 10 juta di deposito 6%/tahun menjadi Rp 17,9 juta dalam 10 tahun.',
          inti: 'Konsistensi dan waktu adalah kunci, bukan besar return.',
          visualId: 'bunga_majemuk',
        ),
      ],
    ),
    ModulEdukasi(
      id: 'k_instrumen_aman',
      judul: 'Instrumen Aman',
      icon: Icons.shield_rounded,
      iconColor: Color(0xFF1565C0),
      iconBg: Color(0xFFE3F2FD),
      subtitle: 'Lanjutkan',
      materi: [
        MateriEdukasi(
          judul: 'Deposito Bank',
          isi:
          'Deposito adalah simpanan berjangka di bank dengan bunga tetap. Dijamin LPS hingga Rp 2 miliar. Cocok untuk tujuan 3-12 bulan ke depan.',
          inti: 'Paling aman: dijamin pemerintah, bunga pasti.',
        ),
        MateriEdukasi(
          judul: 'Obligasi Pemerintah (SBN)',
          isi:
          'Surat Berharga Negara (ORI, SR, SBR) adalah pinjaman ke pemerintah dengan imbal hasil tetap. Lebih tinggi dari deposito, risiko sangat rendah karena dijamin negara.',
          inti: 'Return 5-7%/tahun, risiko sangat rendah.',
        ),
        MateriEdukasi(
          judul: 'Reksa Dana Pasar Uang',
          isi:
          'Investasi di deposito & SBI dengan manajer investasi profesional. Sangat likuid (bisa cair T+1), cocok sebagai dana darurat investasi.',
          inti: 'Lebih fleksibel dari deposito, return setara.',
        ),
      ],
    ),
    ModulEdukasi(
      id: 'k_manajemen_risiko',
      judul: 'Kelola Risiko',
      icon: Icons.security_rounded,
      iconColor: Color(0xFF6A1B9A),
      iconBg: Color(0xFFF3E5F5),
      subtitle: 'Terkunci',
      locked: true,
      materi: [
        MateriEdukasi(
          judul: 'Risiko yang Perlu Diketahui',
          isi:
          'Meski konservatif, ada risiko inflasi (nilai uang turun), risiko likuiditas (dana terkunci), dan risiko bank (meski kecil). Pahami sebelum mulai.',
          inti: 'Tidak ada investasi yang benar-benar nol risiko.',
        ),
        MateriEdukasi(
          judul: 'Membangun Dana Darurat Dulu',
          isi:
          'Sebelum investasi, pastikan dana darurat 3-6x pengeluaran bulanan tersedia di instrumen yang mudah dicairkan. Ini prioritas utama profil konservatif.',
          inti: 'Dana darurat = pondasi keuangan yang kuat.',
        ),
      ],
    ),
    ModulEdukasi(
      id: 'k_perencanaan',
      judul: 'Perencanaan',
      icon: Icons.flag_rounded,
      iconColor: Color(0xFF00695C),
      iconBg: Color(0xFFE0F2F1),
      subtitle: 'Terkunci',
      locked: true,
      materi: [
        MateriEdukasi(
          judul: 'Tujuan Investasi Jangka Pendek',
          isi:
          'Profil konservatif cocok untuk tujuan 1-3 tahun: dana pendidikan anak, DP rumah, persiapan menikah. Pilih instrumen yang jatuh tempo sesuai kebutuhan.',
          inti: 'Selaraskan instrumen dengan jangka waktu tujuan.',
        ),
        MateriEdukasi(
          judul: 'Strategi Laddering Deposito',
          isi:
          'Bagi dana ke beberapa deposito dengan tenor berbeda (1, 3, 6, 12 bulan). Saat satu jatuh tempo, reinvestasikan. Strategi ini menjaga likuiditas sambil tetap dapat bunga optimal.',
          inti: 'Laddering: fleksibel + tetap dapat return maksimal.',
        ),
      ],
    ),
  ];

  // ── MODERAT ──────────────────────────────────
  static List<ModulEdukasi> _modulModerat() => const [
    ModulEdukasi(
      id: 'm_dasar_investasi',
      judul: 'Dasar Investasi',
      icon: Icons.menu_book_rounded,
      iconColor: Color(0xFFE65100),
      iconBg: Color(0xFFFBE9E7),
      subtitle: 'Lanjutkan',
      materi: [
        MateriEdukasi(
          judul: 'Apa itu Investasi?',
          isi:
          'Investasi adalah menanamkan dana untuk pertumbuhan jangka panjang. Profil moderat menyeimbangkan antara keamanan dan pertumbuhan.',
          inti: 'Seimbang: tidak terlalu aman, tidak terlalu agresif.',
        ),
        MateriEdukasi(
          judul: 'Bunga Majemuk',
          isi:
          'Dengan return moderat 8-10%/tahun, Rp 10 juta bisa menjadi Rp 21,6 juta dalam 10 tahun. Kekuatan compound interest bekerja lebih optimal di jangka menengah.',
          inti: 'Waktu + konsistensi = pertumbuhan signifikan.',
          visualId: 'bunga_majemuk',
        ),
      ],
    ),
    ModulEdukasi(
      id: 'm_diversifikasi',
      judul: 'Diversifikasi',
      icon: Icons.pie_chart_rounded,
      iconColor: Color(0xFFE67E22),
      iconBg: Color(0xFFFDF2E3),
      subtitle: 'Lanjutkan',
      materi: [
        MateriEdukasi(
          judul: 'Mengapa Diversifikasi Penting?',
          isi:
          'Diversifikasi menyebar risiko ke berbagai aset. Untuk profil moderat, kombinasi obligasi 50%, saham 30%, dan emas 20% adalah titik awal yang baik.',
          inti: 'Jangan taruh semua telur dalam satu keranjang.',
          visualId: 'diversifikasi',
        ),
        MateriEdukasi(
          judul: 'Reksa Dana Campuran',
          isi:
          'Reksa dana campuran menggabungkan saham dan obligasi dalam satu produk. Cocok untuk moderat karena diversifikasi otomatis dikelola manajer investasi profesional.',
          inti: 'Diversifikasi otomatis, cocok untuk pemula moderat.',
        ),
        MateriEdukasi(
          judul: 'Emas sebagai Lindung Nilai',
          isi:
          'Emas cenderung naik saat pasar saham turun, sehingga cocok sebagai penyeimbang portofolio. Alokasikan 10-20% untuk proteksi nilai portofolio.',
          inti: 'Emas = asuransi portofolio dari guncangan pasar.',
        ),
      ],
    ),
    ModulEdukasi(
      id: 'm_manajemen_risiko',
      judul: 'Manajemen Risiko',
      icon: Icons.shield_outlined,
      iconColor: Color(0xFF7F8C8D),
      iconBg: Color(0xFFF1F2F3),
      subtitle: 'Terkunci',
      locked: true,
      materi: [
        MateriEdukasi(
          judul: 'Risiko vs Return',
          isi:
          'Return lebih tinggi selalu diikuti risiko lebih tinggi. Profil moderat menerima fluktuasi 10-20% nilai portofolio demi return 6-9% per tahun.',
          inti: 'Pahami toleransi fluktuasi sebelum berinvestasi.',
          visualId: 'risiko_return',
        ),
        MateriEdukasi(
          judul: 'Mengelola Emosi Saat Pasar Turun',
          isi:
          'Saat pasar turun 15%, reaksi moderat yang tepat adalah "pantau dulu" — bukan panik jual, bukan tambah beli. Evaluasi apakah fundamental masih bagus.',
          inti: 'Tetap tenang dan berpegang pada rencana awal.',
        ),
      ],
    ),
    ModulEdukasi(
      id: 'm_perencanaan',
      judul: 'Perencanaan',
      icon: Icons.flag_rounded,
      iconColor: Color(0xFF2E7D32),
      iconBg: Color(0xFFE8F5E9),
      subtitle: 'Terkunci',
      locked: true,
      materi: [
        MateriEdukasi(
          judul: 'Tujuan Investasi Jangka Menengah',
          isi:
          'Profil moderat cocok untuk tujuan 3-7 tahun: dana pensiun awal, pendidikan anak, renovasi rumah. Cukup waktu untuk memanfaatkan pertumbuhan pasar modal.',
          inti: 'Horizon 3-7 tahun = waktu optimal untuk profil moderat.',
        ),
        MateriEdukasi(
          judul: 'Dollar-Cost Averaging (DCA)',
          isi:
          'Investasi rutin dengan jumlah tetap setiap bulan tanpa menebak waktu pasar. Strategi ini meratakan harga beli rata-rata dan mengurangi risiko beli di harga puncak.',
          inti: 'Konsistensi DCA lebih baik dari "timing the market".',
        ),
        MateriEdukasi(
          judul: 'Rebalancing Portofolio',
          isi:
          'Tinjau ulang komposisi portofolio setiap 6-12 bulan. Jika saham naik dan porsinya jadi 45% (target 30%), jual sebagian dan pindahkan ke obligasi untuk kembali ke target.',
          inti: 'Rebalancing menjaga profil risiko tetap sesuai rencana.',
        ),
      ],
    ),
  ];

  // ── AGRESIF ──────────────────────────────────
  static List<ModulEdukasi> _modulAgresif() => const [
    ModulEdukasi(
      id: 'a_dasar_saham',
      judul: 'Dasar Saham',
      icon: Icons.candlestick_chart_rounded,
      iconColor: Color(0xFFC0392B),
      iconBg: Color(0xFFFDEDEB),
      subtitle: 'Lanjutkan',
      materi: [
        MateriEdukasi(
          judul: 'Apa itu Saham?',
          isi:
          'Saham adalah bukti kepemilikan sebagian perusahaan. Saat perusahaan untung besar, harga saham naik dan pemegang saham mendapat dividen. Namun harga juga bisa turun signifikan.',
          inti: 'Beli saham = jadi pemilik sebagian perusahaan.',
        ),
        MateriEdukasi(
          judul: 'Potensi Return Agresif',
          isi:
          'Dengan return 10-15%/tahun (histori indeks saham), Rp 10 juta bisa menjadi Rp 40-80 juta dalam 15 tahun. Tapi ada tahun di mana portofolio bisa turun 30-40%.',
          inti: 'High risk, high return — dan perlu mental kuat.',
          visualId: 'bunga_majemuk',
        ),
      ],
    ),
    ModulEdukasi(
      id: 'a_analisis',
      judul: 'Analisis Investasi',
      icon: Icons.analytics_rounded,
      iconColor: Color(0xFF1565C0),
      iconBg: Color(0xFFE3F2FD),
      subtitle: 'Lanjutkan',
      materi: [
        MateriEdukasi(
          judul: 'Analisis Fundamental',
          isi:
          'Menilai nilai intrinsik perusahaan dari laporan keuangan: pendapatan, laba, utang, arus kas. Indikator utama: P/E Ratio, ROE, Debt-to-Equity, dan EPS.',
          inti: 'Beli perusahaan bagus di harga wajar, bukan saham murah.',
        ),
        MateriEdukasi(
          judul: 'Analisis Teknikal Dasar',
          isi:
          'Menganalisis pola harga dan volume perdagangan untuk memprediksi pergerakan harga. Indikator populer: Moving Average, RSI, MACD, dan support/resistance level.',
          inti: 'Teknikal membantu menentukan timing beli/jual yang baik.',
        ),
        MateriEdukasi(
          judul: 'Reksa Dana Saham & ETF',
          isi:
          'Untuk pemula agresif yang belum siap analisis saham sendiri, reksa dana saham dan ETF menawarkan diversifikasi otomatis dengan potensi return tinggi.',
          inti: 'ETF: diversifikasi saham dengan biaya rendah.',
        ),
      ],
    ),
    ModulEdukasi(
      id: 'a_strategi',
      judul: 'Strategi Growth',
      icon: Icons.rocket_launch_rounded,
      iconColor: Color(0xFF6A1B9A),
      iconBg: Color(0xFFF3E5F5),
      subtitle: 'Terkunci',
      locked: true,
      materi: [
        MateriEdukasi(
          judul: 'Growth Investing',
          isi:
          'Memilih saham perusahaan yang tumbuh cepat (revenue, laba, market share). Meski P/E tinggi, investor growth bersedia bayar mahal untuk pertumbuhan masa depan.',
          inti: 'Fokus pada potensi masa depan, bukan harga saat ini.',
        ),
        MateriEdukasi(
          judul: 'Konsentrasi vs Diversifikasi',
          isi:
          'Investor agresif bisa mengonsentrasikan portofolio di 5-10 saham pilihan terbaik untuk return maksimal. Ini berbeda dengan diversifikasi luas yang lebih aman tapi return lebih terbatas.',
          inti: 'Konsentrasi = return lebih tinggi tapi risiko lebih besar.',
        ),
      ],
    ),
    ModulEdukasi(
      id: 'a_psikologi',
      judul: 'Psikologi Trader',
      icon: Icons.psychology_rounded,
      iconColor: Color(0xFF00695C),
      iconBg: Color(0xFFE0F2F1),
      subtitle: 'Terkunci',
      locked: true,
      materi: [
        MateriEdukasi(
          judul: 'Mengelola Drawdown Besar',
          isi:
          'Saat portofolio turun 30-40%, wajar merasa panik. Investor agresif terlatih tidak panic sell karena tahu koreksi adalah bagian normal dari siklus pasar saham.',
          inti: 'Drawdown besar = peluang beli, bukan sinyal keluar.',
        ),
        MateriEdukasi(
          judul: 'Bias Kognitif dalam Investasi',
          isi:
          'FOMO, confirmation bias, overconfidence, dan loss aversion adalah musuh utama investor. Kenali dan atasi sebelum membuat keputusan investasi besar.',
          inti: 'Keputusan investasi terbaik diambil dengan kepala dingin.',
        ),
      ],
    ),
  ];
}

class MateriEdukasi {
  final String judul;
  final String isi;
  final String inti;
  final String? visualId;

  const MateriEdukasi({
    required this.judul,
    required this.isi,
    required this.inti,
    this.visualId,
  });
}

enum StatusModul { selesai, lanjutkan, terkunci }

class ModulProgress {
  static StatusModul statusUntuk({
    required int index,
    required List<ModulEdukasi> daftarModul,
    required Set<String> completedIds,
  }) {
    final modul = daftarModul[index];
    if (completedIds.contains(modul.id)) return StatusModul.selesai;
    if (index == 0) return StatusModul.lanjutkan;
    final modulSebelumnya = daftarModul[index - 1];
    final sebelumnyaSelesai = completedIds.contains(modulSebelumnya.id);
    return sebelumnyaSelesai ? StatusModul.lanjutkan : StatusModul.terkunci;
  }

  static String labelUntuk(StatusModul status) {
    switch (status) {
      case StatusModul.selesai:
        return 'Selesai';
      case StatusModul.lanjutkan:
        return 'Lanjutkan';
      case StatusModul.terkunci:
        return 'Terkunci';
    }
  }
}
