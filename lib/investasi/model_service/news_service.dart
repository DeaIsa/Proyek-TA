import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:genzfin/investasi/model_service/news_models.dart';

class NewsService {
  final String _apiKey = "9cfc1a1bc3d44561b098d1f85566cdec";

  Future<List<Article>> fetchStockNews() async {
    final url = Uri.parse('https://newsapi.org/v2/everything?q=saham+investasi&language=id&apiKey=$_apiKey');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List articles = data['articles'];
        return articles.map((item) => Article.fromJson(item)).toList();
      }
    } catch (e) { print("News Error: $e"); }
    return [];
  }
}