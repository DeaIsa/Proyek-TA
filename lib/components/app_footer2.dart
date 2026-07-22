import 'package:flutter/material.dart';

class AppFooter extends StatelessWidget {
  final Function() onHomeTap;

  const AppFooter({
    super.key,
    required this.onHomeTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      color: Colors.transparent,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background putih untuk area bottom
          Positioned.fill(
            child: Container(
              color: Colors.white,
            ),
          ),

          // Tombol Rumah
          Positioned(
            bottom: 10,
            child: GestureDetector(
              onTap: onHomeTap,
              child: Container(
                height: 65,
                width: 65,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A6847),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.home,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
