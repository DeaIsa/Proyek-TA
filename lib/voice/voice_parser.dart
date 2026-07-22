class VoiceParser {
  static Map<String, dynamic>? parse(String text) {
    text = text.toLowerCase();

    String type = text.contains('masuk') || text.contains('pemasukan')
        ? 'income'
        : 'expense';

    int amount = _extractAmount(text);
    String category = _extractCategory(text);

    if (amount == 0) return null;

    return {
      'type': type,
      'amount': amount,
      'category': category,
      'description': text,
    };
  }

  static int _extractAmount(String text) {
    final regex = RegExp(r'(\d+)(\s?rb|\s?ribu)?');
    final match = regex.firstMatch(text);
    if (match == null) return 0;

    int value = int.parse(match.group(1)!);
    if (match.group(2) != null) value *= 1000;

    return value;
  }

  static String _extractCategory(String text) {
    if (text.contains('makan')) return 'Makan';
    if (text.contains('transport')) return 'Transport';
    if (text.contains('jajan')) return 'Jajan';
    if (text.contains('gaji')) return 'Gaji';
    return 'Lainnya';
  }
}
