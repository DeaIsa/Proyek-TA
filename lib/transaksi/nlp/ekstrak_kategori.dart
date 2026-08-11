import 'package:flutter/services.dart';
import 'package:csv/csv.dart';
import 'package:genzfin/transaksi/nlp/hasil_kategori.dart';
import 'package:genzfin/transaksi/nlp/slang_normalizer.dart';

class _KategoriEntry {
  final String objek;
  final String kategori;
  final String jenis;
  final double confidence;
  final List<String> sinonim;

  const _KategoriEntry({
    required this.objek,
    required this.kategori,
    required this.jenis,
    required this.confidence,
    required this.sinonim,
  });
}

class EkstrakKategori {
  static final List<_KategoriEntry> _data = [];
  static bool _loaded = false;

static Future<void> load() async {
  print("[DEBUG] EkstrakKategori.load() DIPANGGIL.");
  print("[DEBUG] identityHashCode: ${identityHashCode(EkstrakKategori)}");
  print("[DEBUG] _loaded awal: $_loaded");
  if (_loaded) return;
  final csvString = await rootBundle.loadString(
    'assets/kamus/kamus_objek_transaksi.csv',
  );

  final rows = const CsvToListConverter(
    shouldParseNumbers: false,
  ).convert(csvString);

  for (int i = 1; i < rows.length; i++) {
    final row = rows[i];

    if (row.length < 6) continue;
    final objek = row[0].toString().trim().toLowerCase();
    final kategori = row[1].toString().trim();
    final jenis = row[2].toString().trim();
    final sinonim = row[3]
        .toString()
        .split('|')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();
        
    final slangObjek = SlangNormalizer.normalize(objek);
    if (slangObjek != objek && slangObjek.isNotEmpty && !sinonim.contains(slangObjek)) {
      sinonim.add(slangObjek);
    }
    final confidence =
        double.tryParse(row[4].toString()) ?? 0;
    _data.add(
      _KategoriEntry(
        objek: objek,
        kategori: kategori,
        jenis: jenis,
        confidence: confidence,
        sinonim: sinonim,
      ),
    );
  }

  _data.sort(
    (a, b) => b.objek.length.compareTo(a.objek.length),
  );

    _loaded = true;
    print("[DEBUG] _loaded akhir: $_loaded");
    print("[DEBUG] jumlah data CSV termuat: ${_data.length}");
}

  static HasilKategori ekstrak(
    String kalimat,
  ) {
    print("[DEBUG] EkstrakKategori.ekstrak() DIPANGGIL.");
    print("[DEBUG] identityHashCode: ${identityHashCode(EkstrakKategori)}");
    print("[DEBUG] _loaded saat ini: $_loaded");
    if (!_loaded) {
      throw Exception(
        "EkstrakKategori.load() belum dipanggil.",
      );
    }

    final text = kalimat.toLowerCase();

    for (final item in _data) {
      /// exact phrase
      if (RegExp(r'\b' + RegExp.escape(item.objek) + r'\b', caseSensitive: false).hasMatch(text)) {
        return HasilKategori(
          objek: item.objek,
          kategoriDefault: item.kategori,
          jenisTransaksi: item.jenis,
          confidence: item.confidence,
        );
      }

      /// sinonim
      for (final sinonim in item.sinonim) {
        if (RegExp(r'\b' + RegExp.escape(sinonim) + r'\b', caseSensitive: false).hasMatch(text)) {
          return HasilKategori(
            objek: item.objek,
            kategoriDefault: item.kategori,
            jenisTransaksi: item.jenis,
            confidence: item.confidence,
          );
        }
      }
    }

    return const HasilKategori();
  }
}