import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:finance_manager_ta/halaman_pendukung/dashboard.dart';
import 'package:finance_manager_ta/alokasi/alokasi_custom_page.dart';

const Color kPrimaryGreen = Color(0xFF0A6847);

class SelectLogikaPage extends StatefulWidget {
  final int totalIncome;

  const SelectLogikaPage({
    super.key,
    required this.totalIncome,
  });

  @override
  State<SelectLogikaPage> createState() => _SelectLogikaPageState();
}

class _SelectLogikaPageState extends State<SelectLogikaPage> {
  bool _isLoading = false;

  String _formatRupiah(int value) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  Future<void> _simpanDanLanjut(
      int kebutuhan, int keinginan, int investasi) async {
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      final String userId = supabase.auth.currentUser!.id;

      // 1. Simpan riwayat alokasi
      await supabase.from('alokasi').insert({
        'userid': userId,
        'totalpemasukan': widget.totalIncome,
        'anggaranprimer': kebutuhan,
        'anggaransekunder': keinginan,
        'porsitabunganwajib': investasi,
        'metode': '50-30-20',
        'persenkebutuhan': 50,
        'persenkeinginan': 30,
        'persentabungan': 20,
      });

      // 2. Akumulasi saldo anggaran Primer
      final anggaranPrimer = await supabase
          .from('anggaran')
          .select('id, saldo')
          .eq('userid', userId)
          .eq('jenisanggaran', 'Primer')
          .maybeSingle();

      final anggaranSekunder = await supabase
          .from('anggaran')
          .select('id, saldo')
          .eq('userid', userId)
          .eq('jenisanggaran', 'Sekunder')
          .maybeSingle();

      if (anggaranPrimer != null) {
        await supabase.from('anggaran').update({
          'saldo': (anggaranPrimer['saldo'] as int) + kebutuhan,
          'terakhirupdate': DateTime.now().toIso8601String(),
        }).eq('id', anggaranPrimer['id']);
      } else {
        await supabase.from('anggaran').insert({
          'userid': userId,
          'jenisanggaran': 'Primer',
          'saldo': kebutuhan,
        });
      }

      if (anggaranSekunder != null) {
        await supabase.from('anggaran').update({
          'saldo': (anggaranSekunder['saldo'] as int) + keinginan,
          'terakhirupdate': DateTime.now().toIso8601String(),
        }).eq('id', anggaranSekunder['id']);
      } else {
        await supabase.from('anggaran').insert({
          'userid': userId,
          'jenisanggaran': 'Sekunder',
          'saldo': keinginan,
        });
      }

      // 3. Akumulasi tabungan wajib
      final dataTabungan = await supabase
          .from('targettabungan')
          .select('id, saldosaatini')
          .eq('userid', userId)
          .eq('apakahwajib', true)
          .maybeSingle();

      if (dataTabungan != null) {
        await supabase.from('targettabungan').update({
          'saldosaatini':
          (dataTabungan['saldosaatini'] as int) + investasi,
        }).eq('id', dataTabungan['id']);
      } else {
        await supabase.from('targettabungan').insert({
          'userid': userId,
          'namatabungan': 'Tabungan Wajib (20%)',
          'namatampil': 'Tabungan Wajib',
          'saldosaatini': investasi,
          'apakahwajib': true,
        });
      }

      // 4. Tandai sudahalokasi = true
      await supabase.from('profiles').update({
        'sudahalokasi': true,
        'updatedat': DateTime.now().toIso8601String(),
      }).eq('id', userId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Alokasi Berhasil Disimpan & Saldo Diperbarui!"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );

        // ✅ Kembali ke dashboard utama
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const DashboardPage()),
              (route) => false,
        );
      }
    } catch (e) {
      debugPrint("Error detail: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal menyimpan: $e"),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int kebutuhan = widget.totalIncome * 50 ~/ 100;
    final int keinginan = widget.totalIncome * 30 ~/ 100;
    final int investasi = widget.totalIncome * 20 ~/ 100;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Aturan Alokasi",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // BOX TOTAL PEMASUKAN
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: kPrimaryGreen,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: kPrimaryGreen.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Total Pemasukan Anda",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatRupiah(widget.totalIncome),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            "Rekomendasi Aturan 50/30/20",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),

          _readonlyField(
            "Kebutuhan Pokok (50%)",
            _formatRupiah(kebutuhan),
            Icons.fastfood_outlined,
          ),
          _readonlyField(
            "Keinginan & Hiburan (30%)",
            _formatRupiah(keinginan),
            Icons.shopping_bag_outlined,
          ),
          _readonlyField(
            "Tabungan & Investasi (20%)",
            _formatRupiah(investasi),
            Icons.account_balance_wallet_outlined,
          ),

          const SizedBox(height: 40),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isLoading
                  ? null
                  : () =>
                  _simpanDanLanjut(kebutuhan, keinginan, investasi),
              child: _isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : const Text(
                "Gunakan Aturan Ini",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Opsi lain: atur persentase sendiri ──
          Row(
            children: const [
              Expanded(child: Divider()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'atau',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
              Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isLoading
                  ? null
                  : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AlokasiCustomPage(
                        totalIncome: widget.totalIncome),
                  ),
                );
              },
              icon: const Icon(Icons.tune_rounded, size: 20),
              style: OutlinedButton.styleFrom(
                foregroundColor: kPrimaryGreen,
                side: const BorderSide(color: kPrimaryGreen, width: 1.4),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              label: const Text(
                "Atur Alokasi Sendiri (Custom)",
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _readonlyField(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: kPrimaryGreen),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Text(
              value,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}