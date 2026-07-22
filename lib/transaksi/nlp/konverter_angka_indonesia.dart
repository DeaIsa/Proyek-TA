class KonverterAngkaIndonesia {
  static const Map<String, int> _satuan = {
    "nol": 0,
    "satu": 1,
    "se": 1, 
    "dua": 2,
    "tiga": 3,
    "empat": 4,
    "lima": 5,
    "enam": 6,
    "tujuh": 7,
    "delapan": 8,
    "sembilan": 9,
  };

    static const Map<String, int> _sePrefixTerms = {
    "sepuluh": 10,
    "sebelas": 11,
    "seratus": 100,
    "seribu": 1000,
    "sejuta": 1000000,
    "semiliar": 1000000000,
    "semilyar": 1000000000,
  };

  static const Map<String, int> _skala = {
    "miliar": 1000000000,
    "milyar": 1000000000,
    "juta": 1000000,
    "ribu": 1000,
  };

    static int konversi(String text) {
    text = text.toLowerCase().trim();
    if (text.isEmpty) return 0;

    if (_sePrefixTerms.containsKey(text)) {
      return _sePrefixTerms[text]!;
    }

    var tokens = text.split(RegExp(r'\s+'));

     tokens = tokens.expand<String>((t) {
      if (t == "sepuluh" || t == "sebelas") return [t];
      if (_sePrefixTerms.containsKey(t)) {
        final skalaKata = t.substring(2); // buang awalan "se"
        return ["se", skalaKata];
      }
      return [t];
    }).toList();

    int total = 0;
    List<String> sisa = tokens;

    for (final skalaKata in ["miliar", "milyar", "juta", "ribu"]) {
      final idx = sisa.indexOf(skalaKata);
      if (idx == -1) continue;

      final sebelum = sisa.sublist(0, idx);
      final pengali = _skala[skalaKata]!;

      final nilaiSebelum = sebelum.isEmpty ? 1 : _parseRatusan(sebelum);

      total += nilaiSebelum * pengali;
      sisa = sisa.sublist(idx + 1);
    }

    total += _parseRatusan(sisa);

    return total;
  }

   static int _parseRatusan(List<String> tokens) {
    int hasil = 0;
    int current = 0;

    for (final word in tokens) {
      if (word.isEmpty) continue;

      if (_satuan.containsKey(word)) {
        current += _satuan[word]!;
      } else if (word == "sebelas") {
        hasil += 11;
        current = 0;
      } else if (word == "sepuluh") {
        hasil += 10;
        current = 0;
      } else if (word == "belas") {
        current = (current == 0 ? 1 : current) + 10;
        hasil += current;
        current = 0;
      } else if (word == "puluh") {
        current = (current == 0 ? 1 : current) * 10;
        hasil += current;
        current = 0;
      } else if (word == "ratus") {
        current = (current == 0 ? 1 : current) * 100;
        hasil += current;
        current = 0;
      }
      
    }

    hasil += current;
    return hasil;
  }

  @Deprecated('Gunakan konversi() langsung, skala ribu sudah ditangani otomatis')
  static int konversiRibuan(String text) {
  
    return konversi(text);
  }
}