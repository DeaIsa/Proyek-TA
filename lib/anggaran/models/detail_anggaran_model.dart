class DetailAnggaranModel {
  final String id;
  final String anggaranId;

  final String kategori;
  final String namaKategori;

  final int nominalDialokasikan;
  final int nominalTerpakai;

  final DateTime createdAt;

  // Computed — tidak ada kolom ini di DB; dihitung dari dua field di atas
  int get sisaAnggaran => nominalDialokasikan - nominalTerpakai;

  DetailAnggaranModel({
    required this.id,
    required this.anggaranId,
    required this.kategori,
    required this.namaKategori,
    required this.nominalDialokasikan,
    required this.nominalTerpakai,
    required this.createdAt,
  });

  factory DetailAnggaranModel.fromJson(Map<String, dynamic> json) {
    return DetailAnggaranModel(
      id: json['id'],
      anggaranId: json['anggaran_id'],
      kategori: json['jenis_kategori'],
      namaKategori: json['nama_kategori'],
      nominalDialokasikan: json['nominal_dialokasikan'],
      nominalTerpakai: json['nominal_terpakai'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'anggaran_id': anggaranId,
      'jenis_kategori': kategori,
      'nama_kategori': namaKategori,
      'nominal_dialokasikan': nominalDialokasikan,
      'nominal_terpakai': nominalTerpakai,
    };
  }
}