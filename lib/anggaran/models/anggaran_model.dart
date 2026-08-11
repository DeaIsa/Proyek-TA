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
      id: json['id']?.toString() ?? '',
      userid: json['user_id']?.toString() ?? json['userid']?.toString() ?? '',
      alokasiId: json['alokasi_id']?.toString() ?? json['alokasiid']?.toString(),
      namaAnggaran: json['nama_anggaran']?.toString() ?? json['namaanggaran']?.toString() ?? '',
      periodeAwal: json['periode_awal'] != null
          ? DateTime.tryParse(json['periode_awal'].toString())
          : null,
      periodeAkhir: json['periode_berakhir'] != null
          ? DateTime.tryParse(json['periode_berakhir'].toString())
          : (json['periode_akhir'] != null
              ? DateTime.tryParse(json['periode_akhir'].toString())
              : null),
      totalAnggaran: (json['total_anggaran'] as num?)?.toInt() ?? (json['totalanggaran'] as num?)?.toInt() ?? 0,
      sisaTotalAnggaran: (json['sisa_total_anggaran'] as num?)?.toInt() ?? (json['sisatotalanggaran'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? (DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now())
          : (json['createdat'] != null ? (DateTime.tryParse(json['createdat'].toString()) ?? DateTime.now()) : DateTime.now()),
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