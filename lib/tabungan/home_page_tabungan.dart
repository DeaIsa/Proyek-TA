import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'models.dart';
import 'tambah_tabungan.dart';
import 'detail_tabungan.dart';
import '../components/app_header2.dart';
import '../components/app_drawer.dart';
import '../components/app_footer2.dart';

class SavingsHomePage extends StatefulWidget {
  const SavingsHomePage({super.key});

  @override
  State<SavingsHomePage> createState() => _SavingsHomePageState();
}

class _SavingsHomePageState extends State<SavingsHomePage> {
  static const Color akmilDark = Color(0xFF064E3B);
  static const Color emeraldDeep = Color(0xFF065F46);
  static const Color bgSoft = Color(0xFFF8FAFC);

  bool _isLoading = true;
  SavingsGoal? _tabunganWajib;
  List<SavingsGoal> _tabunganTambahan = [];

  @override
  void initState() {
    super.initState();
    _fetchTabungan();
  }

  Future<void> _fetchTabungan() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser!.id;

      final data = await supabase
          .from('targettabungan')
          .select()
          .eq('userid', userId)
          .order('dibuatpada', ascending: true);

      final List<SavingsGoal> semua =
      (data as List).map((e) => SavingsGoal.fromMap(e)).toList();

      if (mounted) {
        setState(() {
          _tabunganWajib = semua.where((e) => e.isWajib).firstOrNull;
          _tabunganTambahan = semua.where((e) => !e.isWajib).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetch tabungan: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(int value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  int get _totalTabungan {
    int total = _tabunganWajib?.saldosaatini ?? 0;
    for (final t in _tabunganTambahan) {
      total += t.saldosaatini;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgSoft,
      appBar: const AppHeader(title: "Tabungan"),
      drawer: const AppDrawer(),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: akmilDark))
          : SafeArea(
        child: RefreshIndicator(
          color: akmilDark,
          onRefresh: _fetchTabungan,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildTotalCard(),
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 32, 24, 12),
                  child: Text(
                    'Tabungan Utama',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
                _buildMandatoryCard(context),
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 32, 24, 4),
                  child: Text(
                    'Tabungan Darurat & Tambahan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
                _buildTambahanList(context),
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildAddButton(context),
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppFooter(
        onHomeTap: () =>
            Navigator.pushReplacementNamed(context, '/dashboard'),
      ),
    );
  }

  Widget _buildTotalCard() {
    final int saldoWajib = _tabunganWajib?.saldosaatini ?? 0;
    final int saldoTambahan =
    _tabunganTambahan.fold(0, (s, e) => s + e.saldosaatini);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.account_balance_wallet_outlined,
                  size: 16, color: akmilDark),
              SizedBox(width: 8),
              Text(
                'TOTAL SALDO TERKUMPUL',
                style: TextStyle(
                  letterSpacing: 1.2,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Colors.blueGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _formatRupiah(_totalTabungan),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),

          // ✅ PERBAIKAN: Wrap agar tidak overflow di layar sempit
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _totalPill("Wajib", saldoWajib, Colors.green),
              _totalPill("Tambahan", saldoTambahan, Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ PERBAIKAN: pill pakai Flexible agar teks tidak overflow
  Widget _totalPill(String label, int amount, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // ✅ penting: hanya sebesar konten
        children: [
          Container(
            width: 6,
            height: 6,
            decoration:
            BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              "$label: ${_formatRupiah(amount)}",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              overflow: TextOverflow.ellipsis, // ✅ potong jika terlalu panjang
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMandatoryCard(BuildContext context) {
    if (_tabunganWajib == null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Center(
          child: Text(
            "Belum ada tabungan wajib.\nLakukan alokasi pertama dulu.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [akmilDark, emeraldDeep]),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'TABUNGAN WAJIB (20%)',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _formatRupiah(_tabunganWajib!.saldosaatini),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      DetailTabunganPage(goal: _tabunganWajib!),
                ),
              ).then((_) => _fetchTabungan()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white24,
                elevation: 0,
                minimumSize: const Size(double.infinity, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Cek Riwayat Alokasi',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTambahanList(BuildContext context) {
    if (_tabunganTambahan.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            children: [
              Icon(Icons.savings_outlined,
                  size: 36, color: Colors.grey[300]),
              const SizedBox(height: 8),
              Text(
                "Belum ada tabungan tambahan",
                style: TextStyle(color: Colors.grey[400], fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: _tabunganTambahan.length,
      itemBuilder: (context, i) {
        final acc = _tabunganTambahan[i];
        final bool isDarurat =
        acc.labelTampil.toLowerCase().contains("darurat");

        return Container(
          margin: const EdgeInsets.only(top: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailTabunganPage(goal: acc),
              ),
            ).then((_) => _fetchTabungan()),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDarurat
                    ? Colors.red.withOpacity(0.08)
                    : Colors.green.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isDarurat
                    ? Icons.warning_amber_rounded
                    : Icons.savings_outlined,
                color: isDarurat ? Colors.red : Colors.green,
              ),
            ),
            title: Text(
              acc.labelTampil,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              _formatRupiah(acc.saldosaatini),
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            trailing: const Icon(
                Icons.arrow_forward_ios_rounded, size: 14),
          ),
        );
      },
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return OutlinedButton(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const TambahTabunganPage()),
      ).then((berhasil) {
        if (berhasil == true) _fetchTabungan();
      }),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 55),
        side: const BorderSide(color: akmilDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_rounded, color: akmilDark),
          SizedBox(width: 8),
          Text(
            'Tambah Tabungan Baru',
            style: TextStyle(
                color: akmilDark, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}