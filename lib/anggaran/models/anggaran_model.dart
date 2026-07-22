class AnggaranModel {
  final String id;
  final String userid;
  final String? alokasiId;      // kolom alokasi_id (nullable FK ke alokasi_keuangan)
  final String namaAnggaran;
  final DateTime? periodeAwal;
  final DateTime? periodeAkhir;
  final int totalAnggaran;
  final int sisaTotalAnggaran;
  final DateTime createdAt;

  AnggaranModel({
    required this.id,
    required this.userid,
    this.alokasiId,
    required this.namaAnggaran,
    this.periodeAwal,
    this.periodeAkhir,
    required this.totalAnggaran,
    required this.sisaTotalAnggaran,
    required this.createdAt,
  });

  factory AnggaranModel.fromJson(Map<String, dynamic> json) {
    return AnggaranModel(
      id: json['id'],
      userid: json['user_id'],
      alokasiId: json['alokasi_id'],
      namaAnggaran: json['nama_anggaran'],
      periodeAwal: json['periode_awal'] != null ? DateTime.parse(json['periode_awal']) : null,
      periodeAkhir: json['periode_akhir'] != null ? DateTime.parse(json['periode_akhir']) : null,
      totalAnggaran: json['total_anggaran'],
      sisaTotalAnggaran: json['sisa_total_anggaran'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userid,
      'alokasi_id': alokasiId,
      'nama_anggaran': namaAnggaran,
      'periode_awal': periodeAwal?.toIso8601String(),
      'periode_akhir': periodeAkhir?.toIso8601String(),
      'total_anggaran': totalAnggaran,
      'sisa_total_anggaran': sisaTotalAnggaran,
    };
  }
}