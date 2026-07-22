// import 'dart:convert';
// import 'package:flutter/services.dart';

// class EkstrakJenisTransaksi {
//   EkstrakJenisTransaksi._();

//   static final Map<String, String> _kamus = {};

//   static Future<void> load() async {
//     if (_kamus.isNotEmpty) return;

//     final csv = await rootBundle.loadString(
//       'assets/kamus/kamus_intent.csv',
//     );

//     final lines = const LineSplitter().convert(csv);

//     for (int i = 1; i < lines.length; i++) {
//       final row = lines[i].trim();

//       if (row.isEmpty) continue;

//       final cols = row.split(',');

//       if (cols.length < 2) continue;

//       _kamus[
//           cols[0].trim().toLowerCase()] =
//           cols[1].trim();
//     }
//   }

//   static String? ekstrak(String text) {
//     final lower = text.toLowerCase();

//     // urutkan berdasarkan panjang supaya
//     // "hasil jual" diprioritaskan daripada "jual"
//     final entries = _kamus.entries.toList()
//       ..sort((a, b) => b.key.length.compareTo(a.key.length));

//     for (final e in entries) {
//       if (lower.contains(e.key)) {
//         return e.value == "pemasukan"
//             ? "Pemasukan"
//             : "Pengeluaran";
//       }
//     }

//     return null;
//   }
// }