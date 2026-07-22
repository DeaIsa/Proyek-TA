class HasilKategori {
  final String? objek;
  final String? kategoriDefault;
  final String? jenisTransaksi;
  final double confidence;

  const HasilKategori({
    this.objek,
    this.kategoriDefault,
    this.jenisTransaksi,
    this.confidence = 0.0,
  });

  bool get ditemukan => objek != null;
}