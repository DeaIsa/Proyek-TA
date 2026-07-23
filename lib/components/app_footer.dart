import 'package:flutter/material.dart';
import 'package:finance_manager_ta/alokasi/input_page.dart'; // Import halaman input alokasi

class AppFooter extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppFooter({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 105,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background Footer Bergelombang
          Positioned.fill(
            child: ClipPath(
              clipper: PremiumWaveClipper(),
              child: Container(
                color: Colors.green.shade800,
              ),
            ),
          ),

          // Tombol Tambah di Tengah (Aksi: Ke Halaman Alokasi)
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: () {
                  // NAVIGASI LANGSUNG KE HALAMAN INPUT ALOKASI
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const InputPemasukanPage()),
                  );
                },
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Wave premium (Tidak ada perubahan di sini agar UI tetap sama)
class PremiumWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    double w = size.width;
    double h = size.height;
    double dip = 28;

    Path path = Path();
    path.moveTo(0, 0);
    path.cubicTo(w * 0.15, 0, w * 0.28, dip, w * 0.50, dip);
    path.cubicTo(w * 0.72, dip, w * 0.85, 0, w, 0);
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}