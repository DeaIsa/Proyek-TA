class Article {
  final String title;
  final String urlToImage;
  final String publishedAt;
  final String sourceName;

  Article({required this.title, required this.urlToImage, required this.publishedAt, required this.sourceName});

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: json['title'] ?? 'No Title',
      urlToImage: json['urlToImage'] ?? 'https://via.placeholder.com/150',
      publishedAt: json['publishedAt'] ?? '',
      sourceName: json['source']['name'] ?? 'News',
    );
  }
}