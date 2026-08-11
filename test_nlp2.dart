import 'dart:math';

class EkstrakNominal {
  EkstrakNominal._();

  static const Map<String, int> _satuanKata = {
    'nol': 0,
    'satu': 1,
    'dua': 2,
    'tiga': 3,
    'empat': 4,
    'lima': 5,
    'enam': 6,
    'tujuh': 7,
    'delapan': 8,
    'sembilan': 9,
  };

  static const Map<String, double> _kataSkalaAngka = {
    'ribu': 1000.0,
    'rb': 1000.0,
    'k': 1000.0,
    'juta': 1000000.0,
    'jt': 1000000.0,
    'miliar': 1000000000.0,
    'milyar': 1000000000.0,
  };

  static const Map<String, int> _slangNominal = {
  'seceng': 1000,
  'cepek': 100,
  'gopek': 500,
  'ceban': 10000,
  'gocap': 50000,
  'sejuta': 1000000,
  'seribu': 1000,
  };

  static const List<String> _bulanUntukProteksi = [
    'januari', 'februari', 'maret', 'april', 'mei', 'juni',
    'juli', 'agustus', 'september', 'oktober', 'november', 'desember',
  ];

  static const Set<String> _kataNomorTerkait = {
    'nol', 'satu', 'dua', 'tiga', 'empat', 'lima', 'enam', 'tujuh',
    'delapan', 'sembilan', 'ratus', 'puluh', 'belas',
    'sepuluh', 'sebelas', 'seratus',
  };

  static int? ekstrak(String teks) {
    return _ekstraksiInternal(teks.toLowerCase())?.nilai;
  }

  static String? cariFrasaMentah(String teksLower) {
    return _ekstraksiInternal(teksLower)?.frasaMentah;
  }

  static _HasilNominal? _ekstraksiInternal(String lower) {
    for (final e in _slangNominal.entries) {
      if (RegExp(r'\b' + e.key + r'\b').hasMatch(lower)) {
        return _HasilNominal(
          nilai: e.value,
          frasaMentah: e.key,
        );
      }
    }
    
    final dariDigit = _dariAngkaDigit(lower);
    if (dariDigit != null) return dariDigit;
    return _dariAngkaKata(lower);
  }

  static _HasilNominal? _dariAngkaDigit(String lower) {
       final pola = RegExp(
      r'(?:rp\.?\s*)?(\d+(?:[.,]\d+)*)\s*(ribu|rb|k|juta|jt|miliar|milyar)?',
      caseSensitive: false,
    );

    final kandidat = <_KandidatDigit>[];

    for (final m in pola.allMatches(lower)) {
      final angkaStr = m.group(1);
      final skalaStr = m.group(2)?.toLowerCase();
      if (angkaStr == null) continue;

      final sebelum = lower.substring(0, m.start);
      final sesudah = lower.substring(m.end);

      final adaSkala = skalaStr != null;

      if (sebelum.trimRight().endsWith('tanggal')) continue;
      if (_diikutiNamaBulan(sesudah)) continue;
      if (_didahuluiNamaBulan(sebelum)) continue;
      // Jangan skip jika ada skala (misal "20 ribu hari ini" tetap 20000)
      if (!adaSkala && _diikutiSatuanWaktu(sesudah)) continue;
      var nilai = _parseAngkaMentah(angkaStr, adaSkala: adaSkala);
      if (adaSkala) {
        nilai *= _kataSkalaAngka[skalaStr] ?? 1;
      }

      if (nilai > 0) {
        kandidat.add(_KandidatDigit(
          nilai: nilai.round(),
          punyaSkala: adaSkala,
          frasa: (m.group(0) ?? '').trim(),
        ));
      }
    }

    if (kandidat.isEmpty) return null;

    kandidat.sort((a, b) {
      if (a.punyaSkala != b.punyaSkala) return a.punyaSkala ? -1 : 1;
      return b.nilai.compareTo(a.nilai);
    });

    final terpilih = kandidat.first;
    return _HasilNominal(nilai: terpilih.nilai, frasaMentah: terpilih.frasa);
  }

  static double _parseAngkaMentah(String s, {required bool adaSkala}) {
    s = s.trim();

    final ribuanPenuh = RegExp(r'^\d{1,3}(?:[.,]\d{3})+$');
    if (ribuanPenuh.hasMatch(s)) {
      return double.parse(s.replaceAll(RegExp(r'[.,]'), ''));
    }

    final desimalPendek = RegExp(r'^\d+[.,]\d{1,2}$');
    if (adaSkala && desimalPendek.hasMatch(s)) {
      return double.parse(s.replaceAll(',', '.'));
    }

    return double.tryParse(s.replaceAll(RegExp(r'[.,]'), '')) ?? 0;
  }

  static bool _diikutiNamaBulan(String sesudah) {
    final pola = RegExp(
      '^\\s*(${_bulanUntukProteksi.join('|')})\\b',
      caseSensitive: false,
    );
    return pola.hasMatch(sesudah);
  }

  static bool _didahuluiNamaBulan(String sebelum) {
    final pola = RegExp(
      '(${_bulanUntukProteksi.join('|')})\\s*\$',
      caseSensitive: false,
    );
    return pola.hasMatch(sebelum.trimRight());
  }

  // [BARU]
  static bool _diikutiSatuanWaktu(String sesudah) {
    final pola = RegExp(
      r'^\s*(hari|minggu|bulan|tahun|jam|menit|detik)\b',
      caseSensitive: false,
    );
    return pola.hasMatch(sesudah);
  }

  static _HasilNominal? _dariAngkaKata(String lower) {
    // simplified
    return null;
  }
}

class _HasilNominal {
  final int nilai;
  final String frasaMentah;
  _HasilNominal({required this.nilai, required this.frasaMentah});
}

class _KandidatDigit {
  final int nilai;
  final bool punyaSkala;
  final String frasa;
  _KandidatDigit({
    required this.nilai,
    required this.punyaSkala,
    required this.frasa,
  });
}

void main() {
  print(EkstrakNominal.ekstrak("hari ini dapat komisi 300.000"));
}
