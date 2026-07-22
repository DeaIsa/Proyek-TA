import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:genzfin/transaksi/transaksi_page.dart';
import 'package:genzfin/halaman_pendukung/dashboard.dart';
import 'package:intl/intl.dart';
import 'package:genzfin/alokasi/alokasi_custom.dart';

const Color kPrimaryGreen = Color(0xFF0A6847);

class SelectLogikaPage extends StatefulWidget {
  final int totalIncome;

  const SelectLogikaPage({
    super.key,
    required this.totalIncome,
  });

  @override
  State<SelectLogikaPage> createState() =>
      _SelectLogikaPageState();
}

class _SelectLogikaPageState
    extends State<SelectLogikaPage> {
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
    int kebutuhan,
    int keinginan,
    int investasi,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final supabase =
          Supabase.instance.client;

      final String userId =
          supabase.auth.currentUser!.id;

      // =========================
      // SIMPAN KE ALOKASI_KEUANGAN
      // =========================
      debugPrint("=== INSERT ALOKASI ===");
      debugPrint(userId);     
      final alokasi = 
      await supabase
          .from('alokasi_keuangan')
          .insert({
        'userid': userId,
        'metode': '5-3-2',
        'total_pendapatan':
            widget.totalIncome,
      })
      .select()
      .single();

      debugPrint("INSERT BERHASIL");

      final alokasiId = alokasi['id'];

      final List<Map<String, dynamic>> detailAlokasiList = [
        {
          'alokasiid': alokasiId,
          'kategori': 'anggaran_primer',
          'nominal': kebutuhan,
        },
        {
          'alokasiid': alokasiId,
          'kategori': 'anggaran_sekunder',
          'nominal': keinginan,
        },
      ];

      if (investasi > 0) {
        detailAlokasiList.add({
          'alokasiid': alokasiId,
          'kategori': 'tabungan',
          'nominal': investasi,
        });
      }

      await supabase.from('detail_alokasi').insert(detailAlokasiList);

      // =========================
      // ANGGARAN 
      // =========================
       final now = DateTime.now();
       final periodeAwal = DateTime(now.year, now.month, 1).toIso8601String();
       final periodeAkhir = DateTime(now.year, now.month + 1, 0, 23, 59, 59).toIso8601String();

       final primer = await supabase
          .from('anggaran')
          .insert({
        'user_id': userId,
        'alokasi_id': alokasiId,
        'nama_anggaran': 'Primer',
        'periode_awal': periodeAwal,
        'periode_akhir': periodeAkhir,
        'total_anggaran': kebutuhan,
        'sisa_total_anggaran': kebutuhan,
      })
      .select()
      .single();

      final sekunder = await supabase
          .from('anggaran')
          .insert({
        'user_id': userId,
        'alokasi_id': alokasiId,
        'nama_anggaran': 'Sekunder',
        'periode_awal': periodeAwal,
        'periode_akhir': periodeAkhir,
        'total_anggaran': keinginan,
        'sisa_total_anggaran': keinginan,
      })
      .select()
      .single();

      // Detail anggaran
      await supabase
          .from('detail_anggaran')
          .insert([
        {
          'anggaran_id': primer['id'],
          'jenis_kategori': 'primer',
          'nama_kategori': 'Primer',
          'nominal_dialokasikan': kebutuhan,
          'nominal_terpakai': 0,
        },
        {
          'anggaran_id': sekunder['id'],
          'jenis_kategori': 'sekunder',
          'nama_kategori': 'Sekunder',
          'nominal_dialokasikan': keinginan,
          'nominal_terpakai': 0,
        }
      ]);

      // =========================
      // UPDATE TABUNGAN WAJIB
      // =========================
      // =========================
      // UPDATE TABUNGAN WAJIB
      // =========================
      if (investasi > 0) {
        final cekTabungan = await supabase
            .from('tabungan')
            .select()
            .eq('user_id', userId)
            .eq('jenis_tabungan', 'investasi')
            .maybeSingle();

        if (cekTabungan != null) {
          await supabase
              .from('tabungan')
              .update({
                'saldo': (cekTabungan['saldo'] as int) + investasi,
              })
              .eq('id', cekTabungan['id']);
        } else {
          await supabase
              .from('tabungan')
              .insert({
                'user_id': userId,
                'jenis_tabungan': 'investasi',
                'nama_tabungan': 'Tabungan Investasi',
                'saldo': investasi,
                'target_nominal': investasi,
                'status': 'aktif',
              });
        }
      }

      // =========================
      // UPDATE PROFILE
      // =========================
      await supabase
          .from('profiles')
          .update({
        'sudahalokasi': true,
        // 'updatedat': DateTime.now()
        //     .toIso8601String(),
      }).eq(
        'id',
        userId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              "Alokasi berhasil disimpan!",
            ),
            backgroundColor:
                Colors.green,
          ),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const DashboardPage(),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint(
        "Error simpan alokasi: $e",
      );

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              "Gagal menyimpan: $e",
            ),
            backgroundColor:
                Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final int kebutuhan =
        widget.totalIncome * 50 ~/ 100;

    final int keinginan =
        widget.totalIncome * 30 ~/ 100;

    final int investasi =
        widget.totalIncome * 20 ~/ 100;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text(
          "Aturan Alokasi",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        backgroundColor: Colors.white,

        foregroundColor: Colors.black,

        elevation: 0,

        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(24),

        children: [
          // =========================
          // TOTAL PEMASUKAN
          // =========================
          Container(
            padding:
                const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: kPrimaryGreen,

              borderRadius:
                  BorderRadius.circular(16),

              boxShadow: [
                BoxShadow(
                  color: kPrimaryGreen
                      .withOpacity(0.3),

                  blurRadius: 10,

                  offset: const Offset(
                    0,
                    4,
                  ),
                ),
              ],
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Text(
                  "Total Pemasukan Anda",

                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _formatRupiah(
                    widget.totalIncome,
                  ),

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          const Text(
            "Rekomendasi Aturan 50/30/20",

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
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
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    kPrimaryGreen,

                padding:
                    const EdgeInsets.symmetric(
                  vertical: 16,
                ),

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
              ),

              onPressed: _isLoading
                  ? null
                  : () =>
                      _simpanDanLanjut(
                        kebutuhan,
                        keinginan,
                        investasi,
                      ),

              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child:
                          CircularProgressIndicator(
                        color:
                            Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      "Gunakan Aturan Ini",

                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                        color:
                            Colors.white,
                      ),
                    ),
            ),
          ),
          
          const SizedBox(height: 16),

          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "atau",
                  style: TextStyle(color: Colors.grey.shade500),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: kPrimaryGreen, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isLoading
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AlokasiCustomPage(
                            totalIncome: widget.totalIncome,
                          ),
                        ),
                      );
                    },
              child: const Text(
                "Atur Alokasi Sendiri (Custom)",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _readonlyField(
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(
        bottom: 20,
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: kPrimaryGreen,
              ),

              const SizedBox(width: 8),

              Text(
                label,

                style: const TextStyle(
                  fontWeight:
                      FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Container(
            width: double.infinity,

            padding:
                const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),

            decoration: BoxDecoration(
              color: Colors.grey[50],

              borderRadius:
                  BorderRadius.circular(
                12,
              ),

              border: Border.all(
                color: Colors.grey[200]!,
              ),
            ),

            child: Text(
              value,

              style: const TextStyle(
                fontSize: 17,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}