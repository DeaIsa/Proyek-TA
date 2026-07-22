import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:genzfin/investasi/model_service/stock_model.dart';

class StockService {
  // Key yang sudah terbukti 200 OK tadi
  final String _rapidApiKey = "a827906a30msh2a7b03f40c9fdafp13c62ejsn231e2db6ecba";

  Future<List<Stock>> fetchStockData() async {
    // Simbol saham yang tadi kamu tes di web
    const String symbols = "BBCA.JK,BBRI.JK,TLKM.JK";

    // URL Host APIDOJO yang sukses tadi
    final url = Uri.parse('https://apidojo-yahoo-finance-v1.p.rapidapi.com/market/v2/get-quotes?region=ID&symbols=$symbols');

    print("--- MENGHUBUNGKAN KE API (STATUS: 200 OK) ---");

    try {
      final response = await http.get(
        url,
        headers: {
          'x-rapidapi-key': _rapidApiKey,
          'x-rapidapi-host': 'apidojo-yahoo-finance-v1.p.rapidapi.com',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Mengambil list hasil dari quoteResponse -> result
        final List results = data['quoteResponse']['result'];

        print("BERHASIL! Menampilkan ${results.length} saham di aplikasi.");

        return results.map((item) {
          return Stock(
            symbol: item['symbol'].toString().replaceAll('.JK', ''),
            name: item['shortName'] ?? 'Saham Indonesia',
            price: (item['regularMarketPrice'] as num).toDouble(),
            change: (item['regularMarketChange'] as num).toDouble(),
            percentChange: (item['regularMarketChangePercent'] as num).toDouble(),
          );
        }).toList();
      } else {
        print("Gagal di Flutter padahal di web OK: ${response.body}");
        return [];
      }
    } catch (e) {
      print("Error koneksi di Flutter: $e");
      return [];
    }
  }
}