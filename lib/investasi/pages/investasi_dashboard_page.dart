import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:finance_manager_ta/components/app_header2.dart';
import 'package:finance_manager_ta/components/app_drawer.dart';
import 'package:finance_manager_ta/components/app_footer2.dart';
import 'package:finance_manager_ta/investasi/model_service/stock_service.dart';
import 'package:finance_manager_ta/investasi/model_service/stock_model.dart';
import '../models/risk_profile_theme.dart';
import '../models/modul_edukasi.dart';
import '../models/produk_rekomendasi.dart';
import 'assessment_risiko_page.dart';
import 'landing_investasi_page.dart';
import 'modul_edukasi_page.dart';
import 'rekomendasi_page.dart';
import 'simulasi_skenario_page.dart';

/// Dashboard Investasi Utama — tampil setelah user sudah punya profil risiko.
/// Sesuai mockup "5. Dashboard Investasi (Utama)".
/// Ditambah section Saham & Berita/Artikel (upload admin via Supabase).
class InvestasiDashboardPage extends StatefulWidget {
  /// null jika user belum melakukan assessment sama sekali.
  final String? riskProfile;

  const InvestasiDashboardPage({super.key, this.riskProfile});

  @override
  State<InvestasiDashboardPage> createState() =>
      _InvestasiDashboardPageState();
}

class _InvestasiDashboardPageState extends State<InvestasiDashboardPage> {
  final StockService _stockService = StockService();
  late Future<List<Stock>> _stockFuture;
  late Future<List<Map<String, dynamic>>> _kontenFuture;
  late Future<List<ProdukRekomendasi>> _rekomendasiFuture;

  Set<String> _completedModuleIds = {};

  /// Profil risiko yang sudah di-resolve (dari widget param atau dari DB)
  String? _resolvedProfile;
  bool _loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _initProfile();
    _loadModulProgress();
  }

  /// Cek profil risiko dari 2 sumber:
  /// 1. widget.riskProfile (sudah dipass dari hasil assessment)
  /// 2. userMetadata Supabase Auth
  /// 3. Tabel profiles (fallback)
  Future<void> _initProfile() async {
    // Kalau sudah ada dari parameter, langsung pakai
    if (widget.riskProfile != null && widget.riskProfile!.trim().isNotEmpty) {
      setState(() {
        // FIX: sebelumnya `_resolvedProfile!.trim()` — _resolvedProfile
        // masih null di titik ini (belum pernah di-set), jadi `!` di situ
        // meledak (Null check operator used on a null value). Harusnya
        // ambil dari widget.riskProfile (parameter yang barusan dicek).
        _resolvedProfile = widget.riskProfile!.trim();
        _loadingProfile = false;
      });
      _loadData();
      return;
    }

    // Cek dari userMetadata
    final user = Supabase.instance.client.auth.currentUser;
    String? profil = user?.userMetadata?['risk_profile'] as String?;

    // Fallback ke tabel profiles
    if ((profil == null || profil.trim().isEmpty) && user != null) {
      try {
        final result = await Supabase.instance.client
            .from('profiles')
            .select('risk_profile')
            .eq('id', user.id)
            .maybeSingle();
        profil = result?['risk_profile'] as String?;
      } catch (e) {
        debugPrint('Error fetching risk_profile: $e');
      }
    }

    if (mounted) {
      setState(() {
        _resolvedProfile = (profil != null && profil!.trim().isNotEmpty)
            ? profil.trim()
            : null;
        _loadingProfile = false;
      });
      _loadData();
    }
  }

  void _loadData() {
    _stockFuture = _stockService.fetchStockData();
    _kontenFuture = _fetchKontenSupabase();
    _rekomendasiFuture =
        ProdukRekomendasi.fetchForProfile(_resolvedProfile ?? 'Moderat');
  }

  void _loadModulProgress() {
    final user = Supabase.instance.client.auth.currentUser;
    final completed = (user?.userMetadata?['completed_modules'] as List?)
        ?.map((e) => e.toString())
        .toSet() ??
        <String>{};
    if (!mounted) return;
    setState(() => _completedModuleIds = completed);
  }

  Future<List<Map<String, dynamic>>> _fetchKontenSupabase() async {
    // Profil risiko user (lowercase) untuk dicocokkan dengan target_profile.
    // Jika user belum assessment, riskProfile null → tampilkan yang 'semua' saja.
    final String profilLower =
    (_resolvedProfile ?? '').trim().toLowerCase();

    final List<String> targetFilter = profilLower.isNotEmpty
        ? ['semua', profilLower]
        : ['semua'];

    final data = await Supabase.instance.client
        .from('investment_articles')
        .select()
        .eq('is_published', true)
        .filter('target_profile', 'in', '(${targetFilter.join(',')})')
        .order('published_at', ascending: false);
    return (data as List).map((e) => e as Map<String, dynamic>).toList();
  }

  Future<void> _bukaUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint("Tidak bisa buka URL: $url");
    }
  }

  @override
  Widget build(BuildContext context) {
    // Loading cek profil
    if (_loadingProfile) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Guard: kalau user belum pernah assessment (riskProfile null),
    // JANGAN tampilkan dashboard dengan profil default 'Moderat'.
    // Arahkan ke LandingInvestasiPage supaya user diajak assessment dulu.
    if (_resolvedProfile == null) {
      return const LandingInvestasiPage();
    }

    final theme = RiskProfileTheme.fromLabel(_resolvedProfile!);
    final modulList = ModulEdukasi.daftarModulUntukProfil(_resolvedProfile!);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: const AppHeader(title: "Investasi"),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        color: theme.mainColor,
        onRefresh: () async {
          setState(() => _loadData());
          _loadModulProgress();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _buildProfilCard(theme),
            const SizedBox(height: 20),
            _buildProgressBelajar(theme, modulList),
            const SizedBox(height: 24),
            _buildModulEdukasiSection(theme, modulList),
            const SizedBox(height: 24),
            _buildBeritaArtikelSection(theme),
            const SizedBox(height: 24),
            FutureBuilder<List<ProdukRekomendasi>>(
              future: _rekomendasiFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final rekomendasiList = snapshot.data ?? [];
                if (rekomendasiList.isEmpty) return const SizedBox.shrink();
                return _buildRekomendasiSection(theme, rekomendasiList);
              },
            ),
            const SizedBox(height: 24),
            _buildSimulasiCard(theme),
            const SizedBox(height: 24),
            _buildSahamSection(),
          ],
        ),
      ),
      bottomNavigationBar: AppFooter(
        onHomeTap: () =>
            Navigator.pushReplacementNamed(context, '/dashboard'),
      ),
    );
  }

  // --- CARD PROFIL RISIKO ---
  Widget _buildProfilCard(RiskProfileTheme theme) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AssessmentRisikoPage(),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.mainColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: theme.mainColor.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profil Risiko Anda',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    theme.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'Lihat Detail',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 11, color: Colors.white.withOpacity(0.9)),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.star_rounded,
                  color: Colors.amber, size: 28),
            ),
          ],
        ),
      ),
    );
  }

  // --- PROGRESS BELAJAR ---
  Widget _buildProgressBelajar(
      RiskProfileTheme theme, List<ModulEdukasi> modulList) {
    final totalModul = modulList.length;
    final modulSelesai = modulList
        .where((m) => _completedModuleIds.contains(m.id))
        .length;
    final percent = totalModul == 0 ? 0.0 : modulSelesai / totalModul;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Progress Belajar',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              Text(
                '$modulSelesai dari $totalModul Modul Selesai',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(theme.mainColor),
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${(percent * 100).round()}%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.mainColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- MODUL EDUKASI ---
  Widget _buildModulEdukasiSection(
      RiskProfileTheme theme, List<ModulEdukasi> modulList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Modul Edukasi',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => ModulEdukasiListPage(riskProfile: _resolvedProfile)),
                );
                _loadModulProgress();
              },
              child: Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.mainColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: modulList.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final modul = modulList[index];
              final status = ModulProgress.statusUntuk(
                index: index,
                daftarModul: modulList,
                completedIds: _completedModuleIds,
              );
              final terkunci = status == StatusModul.terkunci;
              final selesai = status == StatusModul.selesai;
              return GestureDetector(
                onTap: terkunci
                    ? () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Selesaikan modul sebelumnya terlebih dahulu.'),
                    ),
                  );
                }
                    : () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ModulDetailPage(
                        modul: modul,
                        nomor: index + 1,
                        theme: theme,
                        sudahSelesai: selesai,
                        onSelesai: () async {
                          final supabase = Supabase.instance.client;
                          final user = supabase.auth.currentUser;
                          if (user == null) return;
                          final updated =
                          Set<String>.from(_completedModuleIds)
                            ..add(modul.id);
                          try {
                            final existingMetadata =
                                user.userMetadata ?? {};
                            final updatedMetadata =
                            Map<String, dynamic>.from(
                                existingMetadata);
                            updatedMetadata['completed_modules'] =
                                updated.toList();
                            await supabase.auth.updateUser(
                                UserAttributes(data: updatedMetadata));
                          } catch (e) {
                            debugPrint(
                                'Gagal menyimpan progress modul: $e');
                          }
                          if (!mounted) return;
                          setState(
                                  () => _completedModuleIds = updated);
                        },
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 110,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: terkunci
                                  ? Colors.grey.shade200
                                  : modul.iconBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              terkunci
                                  ? Icons.lock_outline_rounded
                                  : modul.icon,
                              color: terkunci
                                  ? Colors.grey.shade500
                                  : modul.iconColor,
                              size: 18,
                            ),
                          ),
                          if (selesai)
                            const Icon(Icons.check_circle_rounded,
                                color: Color(0xFF0A6847), size: 16),
                        ],
                      ),
                      const Spacer(),
                      Text(
                        modul.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ModulProgress.labelUntuk(status),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: terkunci
                              ? Colors.grey.shade500
                              : (selesai
                              ? const Color(0xFF0A6847)
                              : Colors.orange.shade700),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // --- BERITA & ARTIKEL (dari Supabase, upload admin) ---
  Widget _buildBeritaArtikelSection(RiskProfileTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Berita & Artikel Investasi',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _kontenFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return const Text("Gagal memuat berita.");
            }

            final data = snapshot.data ?? [];

            if (data.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: const Center(
                  child: Text(
                    "Belum ada berita atau artikel",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              );
            }

            final beritaList =
            data.where((e) => e['category'] == 'berita').toList();
            final artikelList =
            data.where((e) => e['category'] == 'artikel').toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (beritaList.isNotEmpty) ...[
                  _buildSectionLabel('Berita', Colors.orange),
                  const SizedBox(height: 8),
                  Column(
                    children: beritaList
                        .take(3)
                        .map((item) => _kontenCard(context, item, 'berita'))
                        .toList(),
                  ),
                ],
                if (artikelList.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildSectionLabel('Artikel', theme.mainColor),
                  const SizedBox(height: 8),
                  Column(
                    children: artikelList
                        .take(3)
                        .map((item) => _kontenCard(context, item, 'artikel'))
                        .toList(),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _kontenCard(
      BuildContext context, Map<String, dynamic> item, String category) {
    final bool isBerita = category == 'berita';
    final String tanggal = item['published_at'] != null
        ? item['published_at'].toString().substring(0, 10)
        : '-';
    final String? url = item['url'];
    final bool adaUrl = url != null && url.isNotEmpty;

    return GestureDetector(
      onTap: () async {
        if (adaUrl) {
          await _bukaUrl(url);
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ArtikelDetailPage(data: item),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: item['thumbnail_url'] != null &&
                  item['thumbnail_url'].toString().isNotEmpty
                  ? Image.network(
                item['thumbnail_url'],
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _placeholderImage(isBerita, size: 100),
              )
                  : _placeholderImage(isBerita, size: 100),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: isBerita
                            ? Colors.orange.withOpacity(0.12)
                            : Colors.green.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        category.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: isBerita
                              ? Colors.orange
                              : Colors.green.shade800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['title'] ?? '-',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        color: Color(0xFF1E293B),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.calendar_today_rounded,
                            size: 10, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Text(
                          tanggal,
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade500),
                        ),
                        if (adaUrl) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.open_in_new_rounded,
                              size: 11, color: Colors.blue),
                          const SizedBox(width: 2),
                          const Text(
                            'Buka link',
                            style:
                            TextStyle(fontSize: 10, color: Colors.blue),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderImage(bool isBerita, {double size = 100}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isBerita
            ? Colors.orange.withOpacity(0.1)
            : Colors.green.withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          bottomLeft: Radius.circular(12),
        ),
      ),
      child: Icon(
        isBerita ? Icons.newspaper_rounded : Icons.menu_book_rounded,
        color: isBerita ? Colors.orange : Colors.green.shade800,
        size: 30,
      ),
    );
  }

  // --- REKOMENDASI ---
  Widget _buildRekomendasiSection(
      RiskProfileTheme theme, List<ProdukRekomendasi> rekomendasiList) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rekomendasi untuk Anda',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        const SizedBox(height: 12),
        Row(
          children: rekomendasiList.map((produk) {
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RekomendasiPage(
                        riskProfile: _resolvedProfile ?? 'Moderat',
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding:
                  const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: produk.iconColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(produk.icon,
                            color: produk.iconColor, size: 20),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        produk.nama,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // --- SIMULASI INVESTASI CARD ---
  Widget _buildSimulasiCard(RiskProfileTheme theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.lightBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.mainColor.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Simulasi Investasi',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  'Latih kemampuan pengambilan keputusan melalui simulasi skenario.',
                  style:
                  TextStyle(fontSize: 11.5, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SimulasiSkenarioPage(
                          riskProfile: _resolvedProfile ?? 'Moderat',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.mainColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'Coba Simulasi',
                    style:
                    TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.insights_rounded, color: theme.mainColor, size: 56),
        ],
      ),
    );
  }

  // --- PERGERAKAN SAHAM ---
  Widget _buildSahamSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pergerakan Saham Terkini',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            Text(
              'Live',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<Stock>>(
          future: _stockFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 152,
                child: Center(child: CircularProgressIndicator()),
              );
            } else if (snapshot.hasError ||
                !snapshot.hasData ||
                snapshot.data!.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.signal_wifi_off_rounded,
                        size: 18, color: Colors.grey.shade400),
                    const SizedBox(width: 8),
                    Text(
                      "Gagal memuat data saham (Limit API).",
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              );
            }
            return SizedBox(
              height: 152,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: snapshot.data!.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) =>
                    _sahamCardDinamis(snapshot.data![index]),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _sahamCardDinamis(Stock stock) {
    final bool naik = stock.change >= 0;
    final Color aksen = naik ? const Color(0xFF0A6847) : const Color(0xFFDC2626);
    final Color aksenLembut =
    naik ? const Color(0xFFE9F7EF) : const Color(0xFFFDECEC);

    return Container(
      width: 182,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [aksenLembut, Colors.white],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15.5,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stock.name,
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: aksen,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  naik ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                  size: 17,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            stock.formattedPrice,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
              letterSpacing: -0.4,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: aksen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  naik
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 11,
                  color: Colors.white,
                ),
                const SizedBox(width: 3),
                Text(
                  stock.percentText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ArtikelDetailPage extends StatelessWidget {
  final Map<String, dynamic> data;

  const ArtikelDetailPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final bool isBerita = data['category'] == 'berita';
    final String tanggal = data['published_at'] != null
        ? data['published_at'].toString().substring(0, 10)
        : '-';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Text(
          isBerita ? 'Berita' : 'Artikel',
          style: const TextStyle(
              color: Colors.black87, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isBerita
                    ? Colors.orange.withOpacity(0.1)
                    : Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                (data['category'] ?? '').toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: isBerita ? Colors.orange : Colors.green.shade800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              data['title'] ?? '-',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tanggal,
              style: const TextStyle(fontSize: 12, color: Colors.black45),
            ),
            const SizedBox(height: 16),
            if (data['thumbnail_url'] != null &&
                data['thumbnail_url'].toString().isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  data['thumbnail_url'],
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(),
                ),
              ),
            const SizedBox(height: 20),
            Text(
              data['content'] ?? '-',
              style: const TextStyle(
                fontSize: 15,
                height: 1.7,
                color: Color(0xFF334155),
              ),
            ),
          ],
        ),
      ),
    );
  }
}