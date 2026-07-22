import 'package:flutter/material.dart';

class Stock {
  final String symbol;
  final String name;
  final double price;
  final double change;
  final double percentChange;

  Stock({
    required this.symbol,
    required this.name,
    required this.price,
    required this.change,
    required this.percentChange
  });

  // Logika warna: Hijau jika naik/tetap, Merah jika turun
  Color get color => change >= 0 ? Colors.green : Colors.red;

  // Format Persentase (Contoh: +1.25%)
  String get percentText => "${change >= 0 ? '+' : ''}${percentChange.toStringAsFixed(2)}%";

  // Format Rupiah (Contoh: Rp 10.125)
  String get formattedPrice => "Rp ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}";
}