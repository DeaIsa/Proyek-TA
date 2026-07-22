import 'package:flutter/material.dart';

// =============================================
// SKENARIO SIMULASI (pilihan ganda, statis)
// =============================================
class SkenarioSimulasi {
  final String situasi;
  final List<OpsiSkenario> opsi;

  const SkenarioSimulasi({required this.situasi, required this.opsi});

  static List<SkenarioSimulasi> daftarSkenario() {
    return const [
      SkenarioSimulasi(
        situasi:
            'Anda memiliki uang Rp10.000.000 untuk diinvestasikan. Mana pilihan yang paling sesuai dengan Anda?',
        opsi: [
          OpsiSkenario(
            label: 'Membagi ke beberapa instrumen (ETF, Reksa Dana, Obligasi)',
            icon: Icons.pie_chart_rounded,
            skor: 3,
          ),
          OpsiSkenario(
            label: 'Menempatkan seluruh dana pada saham teknologi',
            icon: Icons.bar_chart_rounded,
            skor: 1,
          ),
          OpsiSkenario(
            label: 'Menyimpan seluruh dana di deposito saja',
            icon: Icons.account_balance_rounded,
            skor: 5,
          ),
        ],
      ),
      SkenarioSimulasi(
        situasi:
            'Nilai investasi Anda turun 20% dalam sebulan terakhir. Apa yang Anda lakukan?',
        opsi: [
          OpsiSkenario(
            label: 'Menunggu kondisi membaik sambil memantau informasi',
            icon: Icons.visibility_outlined,
            skor: 4,
          ),
          OpsiSkenario(
            label: 'Menjual sebagian aset untuk mengurangi kerugian',
            icon: Icons.trending_down_rounded,
            skor: 3,
          ),
          OpsiSkenario(
            label: 'Menjual seluruh aset untuk menghindari kerugian lebih besar',
            icon: Icons.local_cafe_rounded,
            skor: 1,
          ),
        ],
      ),
    ];
  }
}

class OpsiSkenario {
  final String label;
  final IconData icon;
  final int skor;

  const OpsiSkenario({
    required this.label,
    required this.icon,
    required this.skor,
  });
}
