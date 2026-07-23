import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme_controller.dart'; // TODO: sesuaikan path sesuai lokasi file theme_controller.dart kamu

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoading = true;
  bool _isSigningOut = false;
  bool _isUploadingPhoto = false;

  String _fullName = '';
  String _email = '';
  String? _avatarUrl;

  bool _notifEnabled = true;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    setState(() => _isLoading = true);
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final profileData = await supabase
          .from('profiles')
          .select('fullname, avatar_url')
          .eq('id', user.id)
          .maybeSingle();

      if (mounted) {
        setState(() {
          _fullName = profileData?['fullname'] ?? 'Pengguna';
          _email = user.email ?? '-';
          _avatarUrl = profileData?['avatar_url'];
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error Fetching Profile: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ---------- Ganti foto profil ----------

  Future<void> _pickAndUploadAvatar() async {
    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 600,
      );
      if (picked == null) return;

      setState(() => _isUploadingPhoto = true);

      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final file = File(picked.path);
      final ext = picked.path.split('.').last;
      final path = '${user.id}/avatar.$ext';

      await supabase.storage.from('avatars').upload(
        path,
        file,
        fileOptions: const FileOptions(upsert: true),
      );

      final publicUrl = supabase.storage.from('avatars').getPublicUrl(path);
      final bustedUrl = '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      await supabase.from('profiles').update({'avatar_url': bustedUrl}).eq('id', user.id);

      if (mounted) {
        setState(() {
          _avatarUrl = bustedUrl;
          _isUploadingPhoto = false;
        });
      }
    } catch (e) {
      debugPrint("Error Upload Avatar: $e");
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
        _showSnack('Gagal mengunggah foto, coba lagi.', isError: true);
      }
    }
  }

  // ---------- Edit profil ----------

  Future<void> _openEditProfile() async {
    final controller = TextEditingController(text: _fullName);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit Profil',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                style: TextStyle(color: isDark ? Colors.white : const Color(0xFF1E293B)),
                decoration: InputDecoration(
                  labelText: 'Nama Lengkap',
                  filled: true,
                  fillColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, controller.text.trim()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeController.primaryBrand,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Simpan',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (result == null || result.isEmpty || result == _fullName) return;

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) return;

      await supabase.from('profiles').update({'fullname': result}).eq('id', user.id);

      if (mounted) {
        setState(() => _fullName = result);
        _showSnack('Profil berhasil diperbarui.');
      }
    } catch (e) {
      debugPrint("Error Update Profile: $e");
      _showSnack('Gagal menyimpan perubahan.', isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFE5484D) : ThemeController.primaryBrand,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ---------- Logout ----------

  Future<void> _confirmSignOut() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar Akun', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Apakah kamu yakin ingin keluar dari akun ini?'),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE5484D),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirmed == true) await _signOut();
  }

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        // TODO: sesuaikan nama route login kamu jika berbeda dari '/login'
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    } catch (e) {
      debugPrint("Error Sign Out: $e");
      if (mounted) {
        setState(() => _isSigningOut = false);
        _showSnack('Gagal keluar, silakan coba lagi.', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textDark = isDark ? Colors.white : const Color(0xFF1E293B);
    final textLight = isDark ? Colors.grey[400]! : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: ThemeController.primaryBrand))
            : RefreshIndicator(
          color: ThemeController.primaryBrand,
          onRefresh: _fetchProfile,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              _buildHeader(isDark),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel("Akun", textLight),
                    _menuGroup(isDark, [
                      _menuTile(
                        icon: Icons.person_outline_rounded,
                        label: "Edit Profil",
                        onTap: _openEditProfile,
                        textColor: textDark,
                      ),
                      _menuTile(
                        icon: Icons.lock_outline_rounded,
                        label: "Keamanan & Password",
                        onTap: () {},
                        textColor: textDark,
                      ),
                    ]),
                    const SizedBox(height: 22),
                    _sectionLabel("Preferensi", textLight),
                    _menuGroup(isDark, [
                      ValueListenableBuilder<ThemeMode>(
                        valueListenable: ThemeController.instance.themeMode,
                        builder: (context, mode, _) {
                          return _switchTile(
                            icon: mode == ThemeMode.dark
                                ? Icons.dark_mode_rounded
                                : Icons.light_mode_rounded,
                            label: "Tema Gelap",
                            value: mode == ThemeMode.dark,
                            onChanged: (v) => ThemeController.instance.setDark(v),
                            textColor: textDark,
                          );
                        },
                      ),
                      _switchTile(
                        icon: Icons.notifications_none_rounded,
                        label: "Notifikasi",
                        value: _notifEnabled,
                        onChanged: (v) => setState(() => _notifEnabled = v),
                        textColor: textDark,
                      ),
                      _switchTile(
                        icon: Icons.fingerprint_rounded,
                        label: "Login Biometrik",
                        value: _biometricEnabled,
                        onChanged: (v) => setState(() => _biometricEnabled = v),
                        textColor: textDark,
                      ),
                    ]),
                    const SizedBox(height: 22),
                    _sectionLabel("Lainnya", textLight),
                    _menuGroup(isDark, [
                      _menuTile(
                        icon: Icons.help_outline_rounded,
                        label: "Pusat Bantuan",
                        onTap: () {},
                        textColor: textDark,
                      ),
                      _menuTile(
                        icon: Icons.privacy_tip_outlined,
                        label: "Kebijakan Privasi",
                        onTap: () {},
                        textColor: textDark,
                      ),
                      _menuTile(
                        icon: Icons.info_outline_rounded,
                        label: "Tentang Aplikasi",
                        onTap: () {},
                        textColor: textDark,
                      ),
                    ]),
                    const SizedBox(height: 26),
                    _buildLogoutButton(),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        "Finance Manager v1.0.0",
                        style: TextStyle(fontSize: 12, color: textLight),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Header rapi: back button, avatar, nama, dan email semuanya berada
  /// di dalam satu blok gradient — tidak ada elemen yang overlap ke
  /// konten di bawahnya.
  Widget _buildHeader(bool isDark) {
    final initial = _fullName.isNotEmpty ? _fullName[0].toUpperCase() : '?';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [ThemeController.primaryBrand, ThemeController.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: Colors.white),
              ),
              const Text(
                "Profil Saya",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _isUploadingPhoto ? null : _pickAndUploadAvatar,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: ThemeController.primaryBrand.withOpacity(0.12),
                    backgroundImage: _avatarUrl != null ? NetworkImage(_avatarUrl!) : null,
                    child: _avatarUrl == null
                        ? Text(
                      initial,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: ThemeController.primaryBrand,
                      ),
                    )
                        : null,
                  ),
                ),
                if (_isUploadingPhoto)
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                      child: const Center(
                        child: SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: ThemeController.primaryBrand,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            _email,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color, letterSpacing: 0.5),
      ),
    );
  }

  Widget _menuGroup(bool isDark, List<Widget> tiles) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(22),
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
      child: Column(
        children: List.generate(tiles.length * 2 - 1, (i) {
          if (i.isEven) return tiles[i ~/ 2];
          return Divider(
            height: 1,
            indent: 20,
            endIndent: 20,
            color: isDark ? Colors.white.withOpacity(0.06) : Colors.grey.shade100,
          );
        }),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color textColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: ThemeController.primaryBrand.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: ThemeController.primaryBrand, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color textColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: ThemeController.primaryBrand.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: ThemeController.primaryBrand, size: 19),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textColor)),
          ),
          Switch(value: value, onChanged: onChanged, activeColor: ThemeController.primaryBrand),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: _isSigningOut ? null : _confirmSignOut,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFE5484D)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: _isSigningOut
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(color: Color(0xFFE5484D), strokeWidth: 2.2),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.logout_rounded, color: Color(0xFFE5484D), size: 20),
            SizedBox(width: 8),
            Text('Keluar Akun',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFE5484D))),
          ],
        ),
      ),
    );
  }
}