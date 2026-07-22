import 'package:flutter/material.dart';

class VoiceResultModal extends StatelessWidget {
  final Map<String, dynamic> data;

  const VoiceResultModal({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Hasil Voice", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text("Jenis: ${data['type']}"),
          Text("Kategori: ${data['category']}"),
          Text("Jumlah: Rp ${data['amount']}"),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, data);
            },
            child: const Text("Gunakan Transaksi Ini"),
          )
        ],
      ),
    );
  }
}