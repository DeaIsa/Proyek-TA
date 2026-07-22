import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../currency_formatter.dart';
import '../../transaksi/providers/transaksi_provider.dart';
import '../../transaksi/models/transaksi_model.dart';

class DetailTabunganPage extends StatelessWidget {
  final Map<String, dynamic> goal;
  const DetailTabunganPage({super.key, required this.goal});

  // Fungsi pembantu untuk mengubah angka menjadi sebutan bulan (Bahasa Indonesia)
  String getBulanSebutan(int index) {
    List<String> sebutan = [
      "Pertama", "Kedua", "Ketiga", "Keempat", "Kelima",
      "Keenam", "Ketujuh", "Kedelapan", "Kesembilan", "Kesepuluh"
    ];
    if (index < sebutan.length) {
      return "Alokasi Bulan ${sebutan[index]}";
    }
    return "Alokasi Bulan Ke-${index + 1}";
  }

  @override
  Widget build(BuildContext context) {
    const Color akmilDark = Color(0xFF064E3B);
    const Color emeraldDeep = Color(0xFF059669);

    final transaksiProv = Provider.of<TransaksiProvider>(context);
    final riwayatPemasukan = transaksiProv.transaksiList
        .where((t) => t.tabunganId == goal['id'] && t.jenisTransaksi == 'pemasukan')
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(goal['nama_tabungan'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPremiumHeader(akmilDark, emeraldDeep),

            _buildPremiumHeader(akmilDark, emeraldDeep),

            if (goal['jenis_tabungan'] == 'investasi') ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Row(
                  children: [
                    Icon(Icons.event_available_rounded, size: 20, color: Colors.blueGrey),
                    SizedBox(width: 8),
                    Text(
                      'Riwayat Alokasi Bulanan',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                    ),
                  ],
                ),
              ),
              _buildAllocationList(),
            ] else ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Row(
                  children: [
                    Icon(Icons.history_rounded, size: 20, color: Colors.blueGrey),
                    SizedBox(width: 8),
                    Text(
                      'Riwayat Pemasukan Terbaru',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                    ),
                  ],
                ),
              ),
              _buildRiwayatPemasukanList(riwayatPemasukan),
            ],

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> fetchRiwayatAlokasi() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final alokasiResp = await supabase
        .from('alokasi_keuangan')
        .select('id, createdat')
        .eq('userid', user.id)
        .order('createdat', ascending: false);

    if (alokasiResp.isEmpty) return [];

    final alokasiIds = alokasiResp.map((e) => e['id']).toList();
    
    final detailResp = await supabase
        .from('detail_alokasi')
        .select('alokasiid, nominal')
        .eq('kategori', 'tabungan')
        .inFilter('alokasiid', alokasiIds);

    List<Map<String, dynamic>> result = [];
    for (var a in alokasiResp) {
      final detail = (detailResp as List).firstWhere(
        (d) => d['alokasiid'] == a['id'], 
        orElse: () => null
      );
      if (detail != null) {
        result.add({
          'created_at': a['createdat'],
          'nominal': detail['nominal']
        });
      }
    }
    return result;
  }

  Widget _buildAllocationList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: fetchRiwayatAlokasi(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
        }

        final transactions = snapshot.data ?? [];

        if (transactions.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 20),
              child: Text('Belum ada data alokasi masuk', style: TextStyle(color: Colors.grey)),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final trx = transactions[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0FDF4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 20),
                ),
                title: Text(
                  getBulanSebutan(index),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                ),
                subtitle: Text(
                  'Berhasil masuk: ${trx['created_at'] != null ? trx['created_at'].toString().split('T')[0] : '-'}',
                  style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                ),
                trailing: Text(
                  formatRupiah((trx['nominal'] ?? 0).toDouble()),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF064E3B)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRiwayatPemasukanList(List<TransaksiModel> transactions) {
    if (transactions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 20),
          child: Text('Belum ada riwayat pemasukan', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final trx = transactions[index];
        final d = trx.tanggalTransaksi.day.toString().padLeft(2, '0');
        final m = trx.tanggalTransaksi.month.toString().padLeft(2, '0');
        final y = trx.tanggalTransaksi.year.toString();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFF0FDF4),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 20),
            ),
            title: Text(
              trx.judulTransaksi,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
            ),
            subtitle: Text(
              'Tanggal: $d-$m-$y',
              style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
            trailing: Text(
              "+${formatRupiah(trx.nominal.toDouble())}",
              style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF064E3B)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPremiumHeader(Color primary, Color accent) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, accent],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            goal['jenis_tabungan'] == 'investasi'
            ? 'TOTAL TABUNGAN INVESTASI' 
            : 'SALDO TERKUMPUL',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatRupiah(goal['saldo'] ?? 0),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Terupdate secara otomatis',
              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}