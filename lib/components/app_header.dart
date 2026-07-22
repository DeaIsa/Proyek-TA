import 'package:flutter/material.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const AppHeader({
    super.key, 
    required this.title,
    this.actions,
  });

  // DRAWER
  Drawer buildAppDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // HEADER DRAWER
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.blue),
            child: Text(
              "Menu",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // MENU TABUNGAN
          ListTile(
            leading: Icon(Icons.savings_outlined),
            title: Text("Tabungan"),
            onTap: () => Navigator.pushNamed(context, "/"),
          ),

          // MENU ANGGARAN
          ListTile(
            leading: Icon(Icons.wallet_outlined),
            title: Text("Anggaran"),
            onTap: () => Navigator.pushNamed(context, "/"),
          ),

          // MENU TRANSAKSI
          ListTile(
            leading: Icon(Icons.list_alt_outlined),
            title: Text("Transaksi"),
            onTap:() => Navigator.pushNamed(context,"/"),
          ),

          // MENU INVESTASI
          ListTile(
            leading: Icon(Icons.trending_up),
            title: Text("Investasi"),
            onTap: () => Navigator.pushNamed(context, "/"),
          ),

          // MENU LAPORAN KEUANGAN
          ListTile(
            leading: Icon(Icons.insert_chart_outlined),
            title: Text("Laporan Keuangan"),
            onTap: () => Navigator.pushNamed(context, "/laporan"),
          ),

          const Divider(),

          // FAQ
          ListTile(
            leading: Icon(Icons.help_outline),
            title: Text("FAQ"),
            onTap: () => Navigator.pushNamed(context, "/faq"),
          ),

          // ABOUT US
          // Tentang Kami
          ListTile(
            leading: Icon(Icons.info_outline),
            title: Text("Tentang Kami"),
            onTap: () => Navigator.pushNamed(context, "/tentang"),
          ),

          // LOGOUT
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red),
            title: Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () => Navigator.pushNamed(context, "/login"),
          )
        ],
      )
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: preferredSize.height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // MENU ICON
          Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu, size: 26),
              onPressed: () {
                Scaffold.of(ctx).openDrawer();
              },
            ),
          ),

          // TITLE
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),

          // PROFILE ICON
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, "/profile");
            },
            child: const CircleAvatar(
              radius: 18,
              child: Icon(Icons.person),
            ),
          )
        ],
      ),
    );
  }
}
