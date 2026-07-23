import 'package:flutter/material.dart';

class TransactionModel {
  final String id;
  final String type; // "income" or "expense"
  final String category;
  final double amount;
  final DateTime date;
  final String description;

  TransactionModel({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    required this.description,
  });
}

class TransactionProvider with ChangeNotifier {
  final List<TransactionModel> _transactions = [];

  // FILTER STATE
  String? filterType; // income / expense / null
  String? filterCategory;
  DateTime? filterStart;
  DateTime? filterEnd;
  String? filterQuery;

  // untuk hasil filter
  List<TransactionModel> filteredList = [];

  TransactionProvider() {
    _seedMockData();
  }

  List<TransactionModel> get transactions =>
      List.unmodifiable(_transactions.reversed);

  double get totalIncome => _transactions
      .where((t) => t.type == "income")
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == "expense")
      .fold(0.0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;

  void addTransaction(TransactionModel trx) {
    _transactions.add(trx);
    notifyListeners();
  }

  // SETTER FILTER (dipakai oleh modal)
  void setFilterType(String? value) {
    filterType = value;
    notifyListeners();
  }

  void setFilterCategory(String? value) {
    filterCategory = value;
    notifyListeners();
  }

  void setFilterRange(DateTime? start, DateTime? end) {
    filterStart = start;
    filterEnd = end;
    notifyListeners();
  }

  void setFilterQuery(String? q) {
    filterQuery = q;
    notifyListeners();
  }

  // Reset filter
  void clearFilter() {
    filterType = null;
    filterCategory = null;
    filterStart = null;
    filterEnd = null;
    filterQuery = null;
    filteredList = [];
    notifyListeners();
  }

  List<TransactionModel> filterTransactions({
    String? type,
    String? category,
    DateTime? from,
    DateTime? to,
    String? query,
  }) {
    final DateTime start = from ?? DateTime(1900);
    final DateTime end = to ?? DateTime(9999);
    final q = query?.toLowerCase();

    final results = _transactions.where((t) {
      final inRange = !(t.date.isBefore(start) || t.date.isAfter(end));
      final matchType = (type == null) ? true : (t.type == type);
      final matchCategory = (category == null) ? true : (t.category == category);
      final matchQuery = (q == null || q.isEmpty)
          ? true
          : (t.category.toLowerCase().contains(q) ||
             t.description.toLowerCase().contains(q));
      return inRange && matchType && matchCategory && matchQuery;
    }).toList();

    results.sort((a, b) => b.date.compareTo(a.date));
    return results;
  }
  
  void applyFilter({
    String? type,
    String? category,
    DateTime? start,
    DateTime? end,
    String? query,
  }) 
  {
    // UPDATE STATUS
    if (type != null) filterType = type;
    if (category != null) filterCategory = category;
    if (start != null) filterStart = start;
    if (end != null) filterEnd = end;
    if (query != null) filterQuery = query;

    DateTime s = filterStart ?? DateTime(1900);
    DateTime e = filterEnd ?? DateTime(9999);
    final q = filterQuery?.toLowerCase();

    filteredList = _transactions.where((t) {
      final inRange = !(t.date.isBefore(s) || t.date.isAfter(e));
      final matchType = filterType == null ? true : t.type == filterType;
      final matchCategory =
          filterCategory == null ? true : t.category == filterCategory;

      final matchQuery = q == null || q.isEmpty
          ? true
          : (t.category.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q));

      return inRange && matchType && matchCategory && matchQuery;
    }).toList();

    filteredList.sort((a, b) => b.date.compareTo(a.date));

    notifyListeners();
  }

  // FILTER khsusus untuk pencarian realtime (opsional)
  List<TransactionModel> search(String q) {
    return _transactions
        .where((t) =>
            t.category.toLowerCase().contains(q.toLowerCase()) ||
            t.description.toLowerCase().contains(q.toLowerCase()))
        .toList();
  }

  // SUMMARIES
  List<Map<String, dynamic>> weeklySummary({int days = 7}) {
    final now = DateTime.now();
    final List<Map<String, dynamic>> list = [];
    for (int i = days - 1; i >= 0; i--) {
      final day =
          DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final income = _transactions
          .where((t) =>
              t.type == "income" &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (s, t) => s + t.amount);
      final expense = _transactions
          .where((t) =>
              t.type == "expense" &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (s, t) => s + t.amount);
      list.add({
        'date': day,
        'income': income,
        'expense': expense,
      });
    }
    return list;
  }

  // MOCK DATA
  TransactionModel? getById(String id) {
    try {
      return _transactions.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  void _seedMockData() {
    if (_transactions.isNotEmpty) return;

    final now = DateTime.now();
    addTransaction(TransactionModel(
      id: "1",
      type: "income",
      category: "Gaji",
      amount: 2500000,
      date: now.subtract(Duration(days: 2)),
      description: "Gaji bulan ini",
    ));
    addTransaction(TransactionModel(
      id: "2",
      type: "expense",
      category: "Makanan",
      amount: 45000,
      date: now.subtract(Duration(days: 1)),
      description: "Makan siang",
    ));
    addTransaction(TransactionModel(
      id: "3",
      type: "expense",
      category: "Transport",
      amount: 20000,
      date: now.subtract(Duration(days: 3)),
      description: "Ojek",
    ));
    addTransaction(TransactionModel(
      id: "4",
      type: "expense",
      category: "QR Bayar",
      amount: 14500,
      date: now.subtract(Duration(days: 7)),
      description: "QR payment",
    ));
    addTransaction(TransactionModel(
      id: "5",
      type: "income",
      category: "Transfer",
      amount: 500000,
      date: now.subtract(Duration(days: 6)),
      description: "Transfer dari teman",
    ));
  }
}