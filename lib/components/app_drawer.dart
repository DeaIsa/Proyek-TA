import 'package:flutter/material.dart';
import 'package:finance_manager_ta/tabungan/home_page_tabungan.dart';
import 'package:finance_manager_ta/anggaran/home_page.dart';
import 'package:finance_manager_ta/transaksi/transaksi_page.dart';
import 'package:finance_manager_ta/investasi/pages/investasi_dashboard_page.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 70, 20, 30),
            color: const Color(0xFF004B23),
            child: Row(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, size: 40, color: Colors.black87),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Finance Manager",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Selamat datang",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),

          const SizedBox(height: 20),

          // MENU ITEM
          ListTile(
            leading: const Icon(Icons.savings_outlined, color: Colors.black54),
            title: const Text("Tabungan", style: TextStyle(fontSize: 17)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SavingsHomePage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined, color: Colors.black54),
            title: const Text("Anggaran", style: TextStyle(fontSize: 17)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const BudgetHomePage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.swap_horiz, color: Colors.black54),
            title: const Text("Transaksi", style: TextStyle(fontSize: 17)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const TransaksiPage()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.show_chart, color: Colors.black54),
            title: const Text("Investasi", style: TextStyle(fontSize: 17)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const InvestasiDashboardPage()),
              );
            },
          ),

          const Spacer(),

          const Padding(
            padding: EdgeInsets.only(bottom: 20),
            child: Text(
              "v1.0.0",
              style: TextStyle(color: Colors.black38),
            ),
          )
        ],
      ),
    );
  }
}
