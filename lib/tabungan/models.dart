class SavingsGoal {
  final String id;
  final String userId;
  final String namatabungan;
  final String namatampil;
  final int saldosaatini;
  final int targetnominal;      // ✅ tambah kolom target
  final bool apakahwajib;
  final DateTime dibuatpada;

  SavingsGoal({
    required this.id,
    required this.userId,
    required this.namatabungan,
    required this.namatampil,
    required this.saldosaatini,
    required this.targetnominal,
    required this.apakahwajib,
    required this.dibuatpada,
  });

  factory SavingsGoal.fromMap(Map<String, dynamic> map) {
    return SavingsGoal(
      id: map['id'] ?? '',
      userId: map['userid'] ?? '',
      namatabungan: map['namatabungan'] ?? 'Tabungan',
      namatampil: map['namatampil'] ?? map['namatabungan'] ?? 'Tabungan',
      saldosaatini: map['saldosaatini'] ?? 0,
      targetnominal: map['targetnominal'] ?? 0,
      apakahwajib: map['apakahwajib'] ?? false,
      dibuatpada: DateTime.tryParse(map['dibuatpada'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userid': userId,
      'namatabungan': namatabungan,
      'namatampil': namatampil,
      'saldosaatini': saldosaatini,
      'targetnominal': targetnominal,
      'apakahwajib': apakahwajib,
    };
  }

  String get labelTampil =>
      namatampil.isNotEmpty ? namatampil : namatabungan;

  bool get isWajib => apakahwajib;

  // Persentase progres menuju target
  double get persentase =>
      targetnominal > 0 ? (saldosaatini / targetnominal).clamp(0.0, 1.0) : 0.0;

  // Sudah tercapai atau belum
  bool get tercapai => targetnominal > 0 && saldosaatini >= targetnominal;

  SavingsGoal copyWith({int? saldosaatini}) {
    return SavingsGoal(
      id: id,
      userId: userId,
      namatabungan: namatabungan,
      namatampil: namatampil,
      saldosaatini: saldosaatini ?? this.saldosaatini,
      targetnominal: targetnominal,
      apakahwajib: apakahwajib,
      dibuatpada: dibuatpada,
    );
  }
}