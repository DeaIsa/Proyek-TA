import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

const Color kAdminPrimary = Color(0xFF1E3A5F);
const Color kAdminAccent = Color(0xFF2D5F8A);
const Color kAdminBg = Color(0xFFF8FAFC);

/// Daftar opsi target profil risiko untuk artikel/berita.
/// 'semua' artinya konten relevan untuk seluruh profil risiko.
const List<String> kTargetProfileOptions = [
  'semua',
  'konservatif',
  'moderat',
  'agresif',
];

String _targetProfileLabel(String? value) {
  switch (value) {
    case 'konservatif':
      return 'Konservatif';
    case 'moderat':
      return 'Moderat';
    case 'agresif':
      return 'Agresif';
    default:
      return 'Semua Profil';
  }
}

Color _targetProfileColor(String? value) {
  switch (value) {
    case 'konservatif':
      return const Color(0xFF2E7D32);
    case 'moderat':
      return const Color(0xFFEF6C00);
    case 'agresif':
      return const Color(0xFFC62828);
    default:
      return kAdminAccent;
  }
}

class AdminArtikelPage extends StatefulWidget {
  const AdminArtikelPage({super.key});

  @override
  State<AdminArtikelPage> createState() => _AdminArtikelPageState();
}

class _AdminArtikelPageState extends State<AdminArtikelPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  List<Map<String, dynamic>> _beritaList = [];
  List<Map<String, dynamic>> _artikelList = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchArtikel();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchArtikel() async {
    setState(() => _isLoading = true);
    try {
      final supabase = Supabase.instance.client;
      final data = await supabase
          .from('investment_articles')
          .select()
          .order('published_at', ascending: false);

      if (mounted) {
        setState(() {
          _beritaList = (data as List)
              .where((e) => e['category'] == 'berita')
              .map((e) => e as Map<String, dynamic>)
              .toList();
          _artikelList = (data)
              .where((e) => e['category'] == 'artikel')
              .map((e) => e as Map<String, dynamic>)
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetch artikel: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _hapusArtikel(String id) async {
    try {
      await Supabase.instance.client
          .from('investment_articles')
          .delete()
          .eq('id', id);
      _fetchArtikel();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Konten berhasil dihapus'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error hapus: $e");
    }
  }

  void _showHapusDialog(String id, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Konten'),
        content: Text('Yakin ingin menghapus "$title"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _hapusArtikel(id);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _bukaFormTambah(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminFormArtikelPage(category: category),
      ),
    ).then((_) => _fetchArtikel());
  }

  void _bukaFormEdit(Map<String, dynamic> data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminFormArtikelPage(
          category: data['category'],
          existingData: data,
        ),
      ),
    ).then((_) => _fetchArtikel());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAdminBg,
      appBar: AppBar(
        backgroundColor: kAdminPrimary,
        elevation: 0,
        title: const Text(
          'Berita & Artikel',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Berita'),
            Tab(text: 'Artikel'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final category = _tabController.index == 0 ? 'berita' : 'artikel';
          _bukaFormTambah(category);
        },
        backgroundColor: kAdminPrimary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Tambah',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: kAdminPrimary))
          : TabBarView(
        controller: _tabController,
        children: [
          _buildList(_beritaList),
          _buildList(_artikelList),
        ],
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> list) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.article_outlined, size: 60, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text(
              'Belum ada konten',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: kAdminPrimary,
      onRefresh: _fetchArtikel,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (context, i) => _buildKontenCard(list[i]),
      ),
    );
  }

  Widget _buildKontenCard(Map<String, dynamic> item) {
    final bool isPublished = item['is_published'] ?? true;
    final String? thumbnailUrl = item['thumbnail_url'];
    final String? url = item['url'];
    final bool isBerita = item['category'] == 'berita';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail preview
            if (thumbnailUrl != null && thumbnailUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  thumbnailUrl,
                  width: double.infinity,
                  height: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(),
                ),
              ),
            if (thumbnailUrl != null && thumbnailUrl.isNotEmpty)
              const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Text(
                    item['title'] ?? '-',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF1E293B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPublished
                        ? Colors.green.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isPublished ? 'Tayang' : 'Draft',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isPublished ? Colors.green : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),

            // Badge target profil risiko
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _targetProfileColor(item['target_profile'])
                      .withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _targetProfileLabel(item['target_profile']),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _targetProfileColor(item['target_profile']),
                  ),
                ),
              ),
            ),

            // Konten hanya tampil untuk artikel
            if (!isBerita && (item['content'] ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                item['content'] ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  height: 1.5,
                ),
              ),
            ],

            // URL jika ada
            if (url != null && url.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.link_rounded,
                      size: 12, color: Colors.blue),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      url,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.blue,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _bukaFormEdit(item),
                  icon: const Icon(Icons.edit_outlined, size: 14),
                  label: const Text('Edit', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kAdminPrimary,
                    side: const BorderSide(color: kAdminPrimary),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () =>
                      _showHapusDialog(item['id'], item['title']),
                  icon: const Icon(Icons.delete_outline, size: 14),
                  label: const Text('Hapus', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================
// FORM TAMBAH / EDIT
// =============================================

class AdminFormArtikelPage extends StatefulWidget {
  final String category;
  final Map<String, dynamic>? existingData;

  const AdminFormArtikelPage({
    super.key,
    required this.category,
    this.existingData,
  });

  @override
  State<AdminFormArtikelPage> createState() => _AdminFormArtikelPageState();
}

class _AdminFormArtikelPageState extends State<AdminFormArtikelPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  bool _isPublished = true;
  bool _isLoading = false;
  File? _selectedImage;
  String? _existingImageUrl;
  String _targetProfile = 'semua';

  bool get _isEdit => widget.existingData != null;
  bool get _isBerita => widget.category == 'berita';

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _titleController.text = widget.existingData!['title'] ?? '';
      _contentController.text = widget.existingData!['content'] ?? '';
      _urlController.text = widget.existingData!['url'] ?? '';
      _existingImageUrl = widget.existingData!['thumbnail_url'];
      _isPublished = widget.existingData!['is_published'] ?? true;
      _targetProfile = widget.existingData!['target_profile'] ?? 'semua';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pilihGambar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  Future<String?> _uploadGambar() async {
    if (_selectedImage == null) return _existingImageUrl;

    try {
      final supabase = Supabase.instance.client;
      final fileName =
          'thumbnail_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await supabase.storage
          .from('artikel-images')
          .upload(fileName, _selectedImage!);

      final url = supabase.storage
          .from('artikel-images')
          .getPublicUrl(fileName);

      return url;
    } catch (e) {
      debugPrint("Error upload gambar: $e");
      return null;
    }
  }

  Future<void> _simpan() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul tidak boleh kosong'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Untuk artikel, konten wajib diisi
    if (!_isBerita && _contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konten artikel tidak boleh kosong'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final thumbnailUrl = await _uploadGambar();
      final supabase = Supabase.instance.client;

      final payload = {
        'title': _titleController.text.trim(),
        'content': _isBerita ? null : _contentController.text.trim(),
        'thumbnail_url': thumbnailUrl,
        'url': _urlController.text.trim().isEmpty
            ? null
            : _urlController.text.trim(),
        'category': widget.category,
        'is_published': _isPublished,
        'target_profile': _targetProfile,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (_isEdit) {
        await supabase
            .from('investment_articles')
            .update(payload)
            .eq('id', widget.existingData!['id']);
      } else {
        await supabase.from('investment_articles').insert(payload);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEdit
                ? 'Konten berhasil diperbarui'
                : 'Konten berhasil ditambahkan'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("Error simpan: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyimpan konten'),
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
    final String categoryLabel = _isBerita ? 'Berita' : 'Artikel';

    return Scaffold(
      backgroundColor: kAdminBg,
      appBar: AppBar(
        backgroundColor: kAdminPrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          _isEdit ? 'Edit $categoryLabel' : 'Tambah $categoryLabel',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Judul'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _titleController,
              hint: 'Masukkan judul $categoryLabel',
            ),
            const SizedBox(height: 20),

            // Konten hanya untuk artikel
            if (!_isBerita) ...[
              _buildLabel('Konten'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _contentController,
                hint: 'Tulis konten artikel di sini...',
                maxLines: 8,
              ),
              const SizedBox(height: 20),
            ],

            // URL untuk berita
            _buildLabel(_isBerita ? 'URL Berita' : 'URL Sumber (opsional)'),
            const SizedBox(height: 4),
            Text(
              _isBerita
                  ? 'Wajib diisi, klik card akan membuka link berita'
                  : 'Jika diisi, klik card akan membuka link ini',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _urlController,
              hint: 'https://example.com/berita',
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 20),

            _buildLabel('Thumbnail'),
            const SizedBox(height: 8),
            _buildThumbnailPicker(),
            const SizedBox(height: 20),

            _buildLabel('Target Profil Risiko'),
            const SizedBox(height: 4),
            Text(
              'Pilih profil risiko yang paling cocok untuk konten ini. Pilih "Semua Profil" jika relevan untuk semua orang.',
              style: TextStyle(fontSize: 11, color: Colors.grey[500]),
            ),
            const SizedBox(height: 8),
            _buildTargetProfilePicker(),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tayangkan sekarang',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Switch(
                  value: _isPublished,
                  onChanged: (val) => setState(() => _isPublished = val),
                  activeColor: kAdminPrimary,
                ),
              ],
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kAdminPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : Text(
                  _isEdit
                      ? 'Simpan Perubahan'
                      : 'Tambah $categoryLabel',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailPicker() {
    return GestureDetector(
      onTap: _pilihGambar,
      child: Container(
        width: double.infinity,
        height: 160,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
        ),
        child: _selectedImage != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            _selectedImage!,
            fit: BoxFit.cover,
            width: double.infinity,
          ),
        )
            : _existingImageUrl != null && _existingImageUrl!.isNotEmpty
            ? ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            _existingImageUrl!,
            fit: BoxFit.cover,
            width: double.infinity,
            errorBuilder: (_, __, ___) => _placeholderPicker(),
          ),
        )
            : _placeholderPicker(),
      ),
    );
  }

  Widget _buildTargetProfilePicker() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: kTargetProfileOptions.map((value) {
        final bool isSelected = _targetProfile == value;
        final Color color = _targetProfileColor(value);
        return GestureDetector(
          onTap: () => setState(() => _targetProfile = value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? color : Colors.grey.shade300,
                width: isSelected ? 1.6 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  size: 16,
                  color: isSelected ? color : Colors.grey.shade400,
                ),
                const SizedBox(width: 6),
                Text(
                  _targetProfileLabel(value),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? color : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _placeholderPicker() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate_outlined,
            size: 40, color: Colors.grey.shade400),
        const SizedBox(height: 8),
        Text(
          'Ketuk untuk pilih gambar',
          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kAdminPrimary, width: 2),
        ),
      ),
    );
  }
}