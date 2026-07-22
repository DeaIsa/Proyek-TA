class TransaksiModel {
  final String id;
  final String userid;
  final String jenisTransaksi; // "pemasukan" | "pengeluaran"
  final String? detailAnggaranId; // nullable
  final String? tabunganId;       // nullable
  final String judulTransaksi;
  final int nominal;
  final DateTime tanggalTransaksi;
  final String? keterangan;
  final String sumberInput;
  final DateTime createdAt;

  TransaksiModel({
    required this.id,
    required this.userid,
    required this.jenisTransaksi,
    this.detailAnggaranId,
    this.tabunganId,
    required this.judulTransaksi,
    required this.nominal,
    required this.tanggalTransaksi,
    this.keterangan,
    required this.sumberInput,
    required this.createdAt,
  });

  factory TransaksiModel.fromJson(Map<String, dynamic> json) {
    return TransaksiModel(
      id: json['id'],
      userid: json['user_id'],
      jenisTransaksi: json['jenis_transaksi'] ?? 'pengeluaran',
      detailAnggaranId: json['detail_anggaran_id'],
      tabunganId: json['tabungan_id'],
      judulTransaksi: json['judul_transaksi'],
      nominal: json['nominal'],
      tanggalTransaksi: DateTime.parse(json['tanggal_transaksi']),
      keterangan: json['keterangan'],
      sumberInput: json['sumber_input'] ?? 'manual',
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userid,
      'jenis_transaksi': jenisTransaksi,
      'detail_anggaran_id': detailAnggaranId,
      'tabungan_id': tabunganId,
      'judul_transaksi': judulTransaksi,
      'nominal': nominal,
      'tanggal_transaksi': tanggalTransaksi.toIso8601String(),
      'keterangan': keterangan,
      'sumber_input': sumberInput,
    };
  }
}