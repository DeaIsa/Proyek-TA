import 'package:flutter/widgets.dart'; // Mocking
import 'dart:io';

void main() {
  var lower = "tanggal 15 beli maca 20 ribu";
  
  // mock EkstrakNominal
  final nominalMentah = RegExp(r'20 ribu').stringMatch(lower);
  if (nominalMentah != null) {
      lower = lower.replaceFirst(nominalMentah, ' ');
  }
  
  // mock EkstrakTanggal
  final tanggalMentah = RegExp(r'tanggal\s+15').stringMatch(lower);
  if (tanggalMentah != null) {
      lower = lower.replaceFirst(tanggalMentah, ' ');
  }
  
  print("lower setelah hapus: '$lower'");
  
  final dibersihkan = lower
        .replaceAll('-', ' ')
        .replaceAll(RegExp(r'[^a-z\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
        
  print("dibersihkan: '$dibersihkan'");
  
  final tokens = dibersihkan.split(' ').where((t) => t.isNotEmpty).toList();
  final kataKerja = {"beli"};
  final kataPengisi = {"tanggal"}; // is "tanggal" a pengisi? No it's not.
  
  final tersisa = tokens.where((t) => !kataKerja.contains(t) && !kataPengisi.contains(t)).toList();
  print("tersisa: $tersisa");
}
