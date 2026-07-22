class TabunganModel {
  final String id;
  final String userId;
  final String jenisTabungan;
  final String namaTabungan;
  final int saldo;
  final int targetNominal;
  final DateTime? tanggalMulai;
  final DateTime? tanggalBerakhir;
  final String status;
  final DateTime createdAt;

  TabunganModel({
    required this.id,
    required this.userId,
    required this.jenisTabungan,
    required this.namaTabungan,
    required this.saldo,
    required this.targetNominal,
    this.tanggalMulai,
    this.tanggalBerakhir,
    required this.status,
    required this.createdAt,
  });

  factory TabunganModel.fromJson(Map<String, dynamic> json) {
    return TabunganModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      jenisTabungan: json['jenis_tabungan'] as String? ?? 'biasa',
      namaTabungan: json['nama_tabungan'] as String? ?? '',
      saldo: (json['saldo'] as num? ?? 0).toInt(),
      targetNominal: (json['target_nominal'] as num? ?? 0).toInt(),
      tanggalMulai: json['tanggal_mulai'] != null
          ? DateTime.tryParse(json['tanggal_mulai'])
          : null,
      tanggalBerakhir: json['tanggal_berakhir'] != null
          ? DateTime.tryParse(json['tanggal_berakhir'])
          : null,
      status: json['status'] as String? ?? 'aktif',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'jenis_tabungan': jenisTabungan,
      'nama_tabungan': namaTabungan,
      'saldo': saldo,
      'target_nominal': targetNominal,
      'tanggal_mulai': tanggalMulai?.toIso8601String(),
      'tanggal_berakhir': tanggalBerakhir?.toIso8601String(),
      'status': status,
    };
  }

  double get percentage => targetNominal > 0 ? (saldo / targetNominal) : 1.0;
}