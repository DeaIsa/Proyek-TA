import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'stock_model.dart';

class StockService {
  // TODO keamanan: key ini masih tertulis langsung di kode (client-side),
  // jadi bisa dilihat siapa pun yang decompile APK. Untuk sementara cache
  // ke stock_snapshots mengurangi frekuensi panggilan API (jadi kuota key
  // ini lebih awet), tapi belum menyembunyikan key-nya sepenuhnya.
  // Solusi jangka panjang: pindahkan panggilan API ini ke Supabase Edge
  // Function, supaya key disimpan di server bukan di app.
  final String _rapidApiKey = "a827906a30msh2a7b03f40c9fdafp13c62ejsn231e2db6ecba";

  static const String _symbols = "BBCA.JK,BBRI.JK,TLKM.JK";

  Future<List<Stock>> fetchStockData() async {
    final url = Uri.parse(
        'https://apidojo-yahoo-finance-v1.p.rapidapi.com/market/v2/get-quotes?region=ID&symbols=$_symbols');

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
        final List results = data['quoteResponse']['result'];

        final stocks = results.map((item) {
          return Stock(
            symbol: item['symbol'].toString().replaceAll('.JK', ''),
            name: item['shortName'] ?? 'Saham Indonesia',
            price: (item['regularMarketPrice'] as num).toDouble(),
            change: (item['regularMarketChange'] as num).toDouble(),
            percentChange: (item['regularMarketChangePercent'] as num).toDouble(),
          );
        }).toList();

        // Simpan ke stock_snapshots, tidak memblokir hasil ke UI kalau gagal
        _simpanSnapshot(stocks);

        return stocks;
      } else {
        debugPrintApi("Gagal fetch API (status ${response.statusCode}): ${response.body}");
        return _fallbackDariCache();
      }
    } catch (e) {
      debugPrintApi("Error koneksi ke API saham: $e");
      return _fallbackDariCache();
    }
  }

  Future<void> _simpanSnapshot(List<Stock> stocks) async {
    try {
      final supabase = Supabase.instance.client;
      await supabase.from('stock_snapshots').insert(
        stocks
            .map((s) => {
          'symbol': s.symbol,
          'name': s.name,
          'price': s.price,
          'change': s.change,
          'percent_change': s.percentChange,
        })
            .toList(),
      );
    } catch (e) {
      debugPrintApi("Error menyimpan stock_snapshots: $e");
    }
  }

  /// Kalau API luar gagal/limit, pakai snapshot terakhir per simbol
  /// yang tersimpan di Supabase (kalau ada).
  Future<List<Stock>> _fallbackDariCache() async {
    try {
      final supabase = Supabase.instance.client;
      final symbols = _symbols.replaceAll('.JK', '').split(',');

      final List<Stock> hasil = [];
      for (final symbol in symbols) {
        final row = await supabase
            .from('stock_snapshots')
            .select()
            .eq('symbol', symbol)
            .order('fetched_at', ascending: false)
            .limit(1)
            .maybeSingle();

        if (row != null) {
          hasil.add(Stock(
            symbol: row['symbol'] as String,
            name: row['name'] as String? ?? 'Saham Indonesia',
            price: (row['price'] as num).toDouble(),
            change: (row['change'] as num).toDouble(),
            percentChange: (row['percent_change'] as num).toDouble(),
          ));
        }
      }
      return hasil;
    } catch (e) {
      debugPrintApi("Error fallback stock_snapshots: $e");
      return [];
    }
  }

  void debugPrintApi(String message) {
    // ignore: avoid_print
    print(message);
  }
}