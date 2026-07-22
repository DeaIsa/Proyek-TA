class EkstrakTanggal {
  EkstrakTanggal._();

  static const List<String> _namaBulan = [
    'januari', 'februari', 'maret', 'april', 'mei', 'juni',
    'juli', 'agustus', 'september', 'oktober', 'november', 'desember',
  ];

   static const Map<String, int> _namaHari = {
    'senin': 1,
    'selasa': 2,
    'rabu': 3,
    'kamis': 4,
    'jumat': 5,
    'jum at': 5, 
    'sabtu': 6,
    'minggu': 7,
  };

  static const Map<String, int> _angkaKata = {
    'satu': 1, 'dua': 2, 'tiga': 3, 'empat': 4, 'lima': 5,
    'enam': 6, 'tujuh': 7, 'delapan': 8, 'sembilan': 9, 'sepuluh': 10,
  };

    static DateTime? ekstrak(String teks) {
    return _ekstraksiInternal(teks.toLowerCase())?.tanggal;
  }

    static String? cariFrasaMentah(String teksLower) {
    return _ekstraksiInternal(teksLower)?.frasaMentah;
  }

  static _HasilTanggal? _ekstraksiInternal(String lower) {
    return _cariTanggalEksplisit(lower) ??
        _cariDenganNamaBulan(lower) ??
        _cariTanggalSaja(lower) ??
        _cariRelatif(lower) ??
        _cariNamaHari(lower);
  }

   static _HasilTanggal? _cariTanggalEksplisit(String lower) {
    final pola = RegExp(r'(\d{1,2})[\/\-](\d{1,2})(?:[\/\-](\d{2,4}))?');

    for (final m in pola.allMatches(lower)) {
      final hari = int.tryParse(m.group(1)!);
      final bulan = int.tryParse(m.group(2)!);
      if (hari == null || bulan == null) continue;

      var tahun = DateTime.now().year;
      final grupTahun = m.group(3);
      if (grupTahun != null) {
        var y = int.parse(grupTahun);
        if (y < 100) y += 2000;
        tahun = y;
      }

      if (!_tanggalValid(hari, bulan, tahun)) continue;

      return _HasilTanggal(
        tanggal: DateTime(tahun, bulan, hari),
        frasaMentah: m.group(0)!,
      );
    }
    return null;
  }

   static _HasilTanggal? _cariDenganNamaBulan(String lower) {
    final polaBulan = _namaBulan.join('|');
    final pola = RegExp(
      r'(?:tanggal\s+)?(\d{1,2})\s+(' + polaBulan + r')(?:\s+(\d{4}))?',
      caseSensitive: false,
    );

    final m = pola.firstMatch(lower);
    if (m == null) return null;

    final hari = int.tryParse(m.group(1)!);
    if (hari == null) return null;

    final bulan = _namaBulan.indexOf(m.group(2)!) + 1;

    var tahun = DateTime.now().year;
    final grupTahun = m.group(3);
    if (grupTahun != null) tahun = int.parse(grupTahun);

    if (!_tanggalValid(hari, bulan, tahun)) return null;

    return _HasilTanggal(
      tanggal: DateTime(tahun, bulan, hari),
      frasaMentah: m.group(0)!,
    );
  }

   static _HasilTanggal? _cariTanggalSaja(String lower) {
    final pola = RegExp(r'tanggal\s+(\d{1,2})\b');
    final m = pola.firstMatch(lower);
    if (m == null) return null;

    final hari = int.tryParse(m.group(1)!);
    if (hari == null) return null;

    final now = DateTime.now();
    if (!_tanggalValid(hari, now.month, now.year)) return null;

    return _HasilTanggal(
      tanggal: DateTime(now.year, now.month, hari),
      frasaMentah: m.group(0)!,
    );
  }

  static _HasilTanggal? _cariRelatif(String lower) {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final polaAngka = _angkaKata.keys.join('|');

    // hari ini
    if (RegExp(r'\bhari ini\b').hasMatch(lower)) {
      return _HasilTanggal(tanggal: hariIni, frasaMentah: 'hari ini');
    }
    // tadi
    if (RegExp(r'\btadi(?:\s+(pagi|siang|sore|malam))?\b')
      .hasMatch(lower)) {
      final m = RegExp(r'\btadi(?:\s+(pagi|siang|sore|malam))?\b')
        .firstMatch(lower)!;

      return _HasilTanggal(
        tanggal: hariIni,
        frasaMentah: m.group(0)!,
      );
    }
    // kemarin
    if (RegExp(r'\bkemarin(?:\s+(pagi|siang|sore|malam))?\b').hasMatch(lower)) {
      final m = RegExp(r'\bkemarin(?:\s+(pagi|siang|sore|malam))?\b')
        .firstMatch(lower)!;

      return _HasilTanggal(
        tanggal: hariIni.subtract(const Duration(days: 1)),
        frasaMentah: m.group(0)!,
      );
    }
    // besok
    if (RegExp(r'\bbesok\b').hasMatch(lower)) {
      return _HasilTanggal(
        tanggal: hariIni.add(const Duration(days: 1)),
        frasaMentah: 'besok',
      );
    }
    // lusa
    if (RegExp(r'\blusa\b').hasMatch(lower)) {
      return _HasilTanggal(
        tanggal: hariIni.add(const Duration(days: 2)),
        frasaMentah: 'lusa',
      );
    }
    // minggu lalu
    if (RegExp(r'\bminggu lalu\b').hasMatch(lower)) {
      return _HasilTanggal(
        tanggal: hariIni.subtract(const Duration(days: 7)),
        frasaMentah: 'minggu lalu',
      );
    }
    // bulan lalu
    if (RegExp(r'\bbulan lalu\b').hasMatch(lower)) {
      return _HasilTanggal(
        tanggal: DateTime(
          hariIni.year,
          hariIni.month - 1,
          hariIni.day,
        ),
        frasaMentah: 'bulan lalu',
      );
    }
    // tahun lalu
    if (RegExp(r'\btahun lalu\b').hasMatch(lower)) {
      return _HasilTanggal(
        tanggal: DateTime(
          hariIni.year - 1,
          hariIni.month,
          hariIni.day,
        ),
        frasaMentah: 'tahun lalu',
      );
    }
    // awal bulan
    if (RegExp(r'awal\s+bulan').hasMatch(lower)) {
      return _HasilTanggal(
        tanggal: DateTime(hariIni.year, hariIni.month, 1),
        frasaMentah: 'awal bulan',
      );
    }
    // akhir bulan
    if (RegExp(r'akhir\s+bulan').hasMatch(lower)) {
      return _HasilTanggal(
        tanggal: DateTime(hariIni.year, hariIni.month + 1, 0),
        frasaMentah: 'akhir bulan',
      );
    }
    // awal minggu
    if (RegExp(r'awal\s+minggu').hasMatch(lower)) {
      final selisih = hariIni.weekday - 1;
      return _HasilTanggal(
        tanggal: hariIni.subtract(Duration(days: selisih)),
        frasaMentah: 'awal minggu',
      );
    }
    // akhir minggu
    if (RegExp(r'akhir\s+minggu').hasMatch(lower)) {
      final selisih = 7 - hariIni.weekday;
      return _HasilTanggal(
        tanggal: hariIni.add(Duration(days: selisih)),
        frasaMentah: 'akhir minggu',
      );
    }
    // X hari lalu
    Match? m = RegExp(
      r'(\d+|' + polaAngka + r')\s+hari\s+(?:yang\s+)?lalu',
    ).firstMatch(lower);
    if (m != null) {
      final jumlah =
          int.tryParse(m.group(1)!) ??
          _angkaKata[m.group(1)!];

      if (jumlah != null) {
        return _HasilTanggal(
          tanggal: hariIni.subtract(
            Duration(days: jumlah),
          ),
          frasaMentah: m.group(0)!,
        );
      }
    }
    // X minggu lalu
    m = RegExp(
      r'(\d+|' + polaAngka + r')\s+minggu\s+(?:yang\s+)?lalu',
    ).firstMatch(lower);
    if (m != null) {
      final jumlah =
        int.tryParse(m.group(1)!) ??
        _angkaKata[m.group(1)!];

      if (jumlah != null) {
        return _HasilTanggal(
          tanggal: hariIni.subtract(
            Duration(days: jumlah * 7),
          ),
          frasaMentah: m.group(0)!,
        );
      }
    }
     // X bulan lalu
    m = RegExp(
      r'(\d+|' + polaAngka + r')\s+bulan\s+(?:yang\s+)?lalu',
    ).firstMatch(lower);

    if (m != null) {
      final jumlah =
          int.tryParse(m.group(1)!) ??
          _angkaKata[m.group(1)!];

      if (jumlah != null) {
        return _HasilTanggal(
          tanggal: DateTime(
            hariIni.year,
            hariIni.month - jumlah,
            hariIni.day,
          ),
          frasaMentah: m.group(0)!,
        );
      }
    }
    // X tahun lalu
    m = RegExp(
      r'(\d+|' + polaAngka + r')\s+tahun\s+(?:yang\s+)?lalu',
    ).firstMatch(lower);

    if (m != null) {
      final jumlah =
        int.tryParse(m.group(1)!) ??
        _angkaKata[m.group(1)!];
      if (jumlah != null) {
        return _HasilTanggal(
          tanggal: DateTime(
            hariIni.year - jumlah,
            hariIni.month,
            hariIni.day,
          ),
          frasaMentah: m.group(0)!,
        );
      }
    }
    return null;
  }

  static _HasilTanggal? _cariNamaHari(String lower) {
    final polaNamaHari = _namaHari.keys.join('|');
    final pola = RegExp(
    r'(?:hari\s+)?(' +
        polaNamaHari +
        r')(\s+kemarin)?\b',
    caseSensitive: false,
    );
    final m = pola.firstMatch(lower);
    if (m == null) return null;

    final target = _namaHari[m.group(1)]!;
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);

    var selisih = hariIni.weekday - target;
    if (selisih < 0) {
      selisih += 7;
    }
    if (m.group(2) != null) {
      selisih += 7;
    }

    return _HasilTanggal(
      tanggal: hariIni.subtract(Duration(days: selisih)),
      frasaMentah: m.group(0)!,
    );
  }

   static bool _tanggalValid(int hari, int bulan, int tahun) {
    if (bulan < 1 || bulan > 12) return false;
    if (hari < 1) return false;

    final hariDalamBulanIni = DateTime(tahun, bulan + 1, 0).day;
    return hari <= hariDalamBulanIni;
  }
}

class _HasilTanggal {
  final DateTime tanggal;
  final String frasaMentah;
  _HasilTanggal({required this.tanggal, required this.frasaMentah});
}