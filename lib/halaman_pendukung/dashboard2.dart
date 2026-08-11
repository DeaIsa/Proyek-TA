import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

import '../tabungan/home_page_tabungan.dart';
import '../anggaran/home_page.dart';
import '../transaksi/transaksi_page.dart';
import '../investasi/pages/investasi_dashboard_page.dart';
import '../alokasi/input_page.dart';
import '../components/app_footer.dart';
import '../halaman_pendukung/profile_page.dart';
import '../halaman_pendukung/theme_controller.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isLoading = true;

  int _totalSaldo = 0;
  int _saldoPrimer = 0;
  int _saldoSekunder = 0;
  int _totalTabungan = 0;
  String _namaUser = '';
  List<Map<String, dynamic>> _recentTransactions = [];

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final anggaranList = await supabase
          .from('anggaran')
          .select('jenisanggaran, saldo')
          .eq('userid', user.id);

      final results = await Future.wait([
        supabase
            .from('alokasi')
            .select('totalpemasukan')
            .eq('userid', user.id)
            .order('tanggal', ascending: false)
            .limit(1)
            .maybeSingle(),
        supabase
            .from('targettabungan')
            .select('saldosaatini')
            .eq('userid', user.id)
            .eq('apakahwajib', true)
            .maybeSingle(),
        supabase
            .from('transaksi')
            .select()
            .eq('userid', user.id)
            .order('tanggaltransaksi', ascending: false)
            .limit(3),
        supabase.from('profiles').select('fullname').eq('id', user.id).maybeSingle(),
      ]);

      final alokasiData = results[0] as Map<String, dynamic>?;
      final tabunganData = results[1] as Map<String, dynamic>?;
      final txData = results[2] as List<dynamic>;
      final profileData = results[3] as Map<String, dynamic>?;

      int saldoPrimer = 0;
      int saldoSekunder = 0;
      for (final item in anggaranList) {
        if (item['jenisanggaran'] == 'Primer') {
          saldoPrimer = item['saldo'] ?? 0;
        } else if (item['jenisanggaran'] == 'Sekunder') {
          saldoSekunder = item['saldo'] ?? 0;
        }
      }

      if (mounted) {
        setState(() {
          _totalSaldo = alokasiData?['totalpemasukan'] ?? 0;
          _saldoPrimer = saldoPrimer;
          _saldoSekunder = saldoSekunder;
          _totalTabungan = tabunganData?['saldosaatini'] ?? 0;
          _namaUser = profileData?['fullname'] ?? user.email ?? 'Pengguna';
          _recentTransactions = List<Map<String, dynamic>>.from(txData);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error Fetching Dashboard: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(int value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  String _formatTanggal(String? raw) {
    if (raw == null) return '';
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat('dd MMM yyyy', 'id_ID').format(dt);
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textDark = isDark ? Colors.white : const Color(0xFF1E293B);
    final textLight = isDark ? Colors.grey[400]! : const Color(0xFF64748B);

    return Scaffold(
      // Tidak diberi backgroundColor manual -> otomatis ikut
      // theme.scaffoldBackgroundColor (terang/gelap sesuai ThemeController).
      bottomNavigationBar: AppFooter(
        currentIndex: 0,
        onTap: (index) {
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InputPemasukanPage()),
            ).then((_) => _fetchDashboardData());
          }
        },
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: ThemeController.primaryBrand))
            : RefreshIndicator(
          color: ThemeController.primaryBrand,
          onRefresh: _fetchDashboardData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(textDark, textLight),
                const SizedBox(height: 24),
                _buildBalanceCard(),
                const SizedBox(height: 32),
                _sectionTitle("Menu Utama", "Kelola keuanganmu", textDark, textLight),
                _buildFeatureGrid(),
                const SizedBox(height: 32),
                _sectionTitle("Tabungan Wajib", "Total akumulasi (20%)", textDark, textLight),
                _buildSavingCard(isDark, textLight),
                const SizedBox(height: 32),
                _sectionTitle("Kontrol Anggaran", "Sisa limit belanja", textDark, textLight),
                _buildBudgetAnalysis(isDark),
                const SizedBox(height: 32),
                _sectionTitle("Aktivitas Terbaru", "3 transaksi terakhir", textDark, textLight),
                _buildRecentTransactions(isDark, textLight),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color textDark, Color textLight) {
    final sapaan = _namaUser.isNotEmpty ? _namaUser.split(' ').first : 'Pengguna';
    final initial = _namaUser.isNotEmpty ? _namaUser[0].toUpperCase() : '?';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Overview", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textDark)),
            Text("Halo, $sapaan 👋", style: TextStyle(color: textLight, fontSize: 14)),
          ],
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ).then((_) => _fetchDashboardData());
          },
          child: CircleAvatar(
            backgroundColor: ThemeController.primaryBrand.withOpacity(0.1),
            child: Text(
              initial,
              style: TextStyle(color: ThemeController.primaryBrand, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          colors: [ThemeController.primaryBrand, ThemeController.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: ThemeController.primaryBrand.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Pemasukan Terakhir", style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(
            _formatRupiah(_totalSaldo),
            style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _balancePill("Primer", _saldoPrimer, Colors.white38),
              _balancePill("Sekunder", _saldoSekunder, Colors.white24),
            ],
          ),
        ],
      ),
    );
  }

  Widget _balancePill(String label, int amount, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 2),
          Text(
            _formatRupiah(amount),
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _featureItem(Icons.savings_outlined, "Tabungan", Colors.blue, const SavingsHomePage()),
        _featureItem(Icons.pie_chart_outline, "Anggaran", Colors.orange, const BudgetHomePage()),
        _featureItem(Icons.receipt_long_outlined, "Transaksi", Colors.purple, const TransaksiPage()),
        _featureItem(Icons.trending_up, "Investasi", Colors.teal, const InvestasiDashboardPage()),
      ],
    );
  }

  Widget _featureItem(IconData icon, String label, Color color, Widget page) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      ).then((_) => _fetchDashboardData()),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.15)),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSavingCard(bool isDark, Color textLight) {
    return _baseCard(
      isDark,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.savings_outlined, color: Colors.blue, size: 32),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Tabungan Terkumpul", style: TextStyle(color: textLight, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                _formatRupiah(_totalTabungan),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetAnalysis(bool isDark) {
    double pPrimer = _totalSaldo > 0 ? _saldoPrimer / (_totalSaldo * 0.5) : 0;
    double pSekunder = _totalSaldo > 0 ? _saldoSekunder / (_totalSaldo * 0.3) : 0;

    return _baseCard(
      isDark,
      child: Column(
        children: [
          _progressRow(isDark, "Primer (Kebutuhan)", pPrimer.clamp(0.0, 1.0), ThemeController.primaryBrand, _saldoPrimer),
          const SizedBox(height: 16),
          _progressRow(isDark, "Sekunder (Keinginan)", pSekunder.clamp(0.0, 1.0), Colors.orange, _saldoSekunder),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions(bool isDark, Color textLight) {
    if (_recentTransactions.isEmpty) {
      return _baseCard(
        isDark,
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 40, color: isDark ? Colors.grey[700] : Colors.grey[300]),
            const SizedBox(height: 8),
            Text("Belum ada transaksi", style: TextStyle(color: textLight)),
          ],
        ),
      );
    }

    return _baseCard(
      isDark,
      child: Column(
        children: _recentTransactions.map((tx) {
          final String judul = tx['judultransaksi'] ?? 'Tanpa Judul';
          final String kategori = tx['kategoridetail'] ?? 'Umum';
          final int nominal = tx['nominal'] ?? 0;
          final String jenis = tx['jenisanggaran'] ?? '';
          final String jenisTransaksi = tx['jenis_transaksi'] ?? tx['jenistransaksi'] ?? tx['jenisTransaksi'] ?? 'pengeluaran';
          final String tanggal = _formatTanggal(tx['tanggaltransaksi']);
          final bool isPrimer = jenis == 'Primer';

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isPrimer ? Colors.green.withOpacity(0.08) : Colors.orange.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isPrimer ? Icons.shopping_cart_outlined : Icons.celebration_outlined,
                    color: isPrimer ? Colors.green : Colors.orange,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        judul,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text("$kategori • $tanggal", style: TextStyle(fontSize: 11, color: textLight)),
                    ],
                  ),
                ),
                Text(
                  jenisTransaksi == 'pemasukan' 
                      ? "+${_formatRupiah(nominal)}" 
                      : "-${_formatRupiah(nominal)}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 13, 
                    color: jenisTransaksi == 'pemasukan' ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _sectionTitle(String title, String sub, Color textDark, Color textLight) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textDark)),
        Text(sub, style: TextStyle(color: textLight, fontSize: 12)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _baseCard(bool isDark, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100),
        boxShadow: isDark
            ? []
            : [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _progressRow(bool isDark, String label, double val, Color color, int amount) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            Text(
              _formatRupiah(amount),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: val,
            color: color,
            backgroundColor: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade100,
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}