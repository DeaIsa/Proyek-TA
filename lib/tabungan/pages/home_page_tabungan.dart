import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:genzfin/currency_formatter.dart';
import 'package:genzfin/tabungan/providers/tabungan_provider.dart';
import 'package:genzfin/tabungan/pages/tambah_tabungan.dart';
import 'package:genzfin/tabungan/pages/detail_tabungan.dart';
import 'package:genzfin/transaksi/providers/transaksi_provider.dart';

// COMPONENTS
import 'package:genzfin/components/app_header2.dart';
import 'package:genzfin/components/app_drawer.dart';
import 'package:genzfin/components/app_footer2.dart';

class SavingsHomePage extends StatefulWidget {
  const SavingsHomePage({super.key});

  @override
  State<SavingsHomePage> createState() => _SavingsHomePageState();
}

class _SavingsHomePageState extends State<SavingsHomePage> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TabunganProvider>(
        context,
        listen: false,
      ).fetchTabungan();

      final transProv = Provider.of<TransaksiProvider>(context, listen: false);
      if (transProv.transaksiList.isEmpty) {
        transProv.getTransaksi();
      }
    });
  }

  double calculateTotalSavings(List<dynamic> data) {
    double total = 0;

    for (var item in data) {
      total +=
          (item['saldo'] ?? 0)
              .toDouble();
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {

    final provider =
        Provider.of<TabunganProvider>(context);

    const Color akmilDark = Color(0xFF064E3B);
    const Color emeraldDeep = Color(0xFF065F46);
    const Color bgSoft = Color(0xFFF8FAFC);

    final mandatorySavings = provider.tabunganList
        .where((e) => e['jenis_tabungan'] == 'investasi')
        .toList();

    final otherAccounts = provider.tabunganList
        .where((e) => e['jenis_tabungan'] != 'investasi')
        .toList();

    // DEBUG: lacak data dari provider ke UI
    debugPrint('[HomeTabungan] tabunganList: ${provider.tabunganList}');
    debugPrint('[HomeTabungan] wajib: ${mandatorySavings.length}, lainnya: ${otherAccounts.length}');

    return Scaffold(
      backgroundColor: bgSoft,

      appBar: const AppHeader(
        title: "Tabungan",
      ),

      drawer: const AppDrawer(),

      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SafeArea(
              child: SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    const SizedBox(height: 20),

                    // TOTAL CARD
                    _buildModernTotalCard(
                      akmilDark,
                      calculateTotalSavings(
                        provider.tabunganList,
                      ),
                    ),

                    // TABUNGAN WAJIB
                    const Padding(
                      padding: EdgeInsets.fromLTRB(
                        24,
                        32,
                        24,
                        12,
                      ),
                      child: Text(
                        'Tabungan Utama',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Color(0xFF334155),
                        ),
                      ),
                    ),

                    mandatorySavings.isEmpty
                        ? const Padding(
                            padding:
                                EdgeInsets.symmetric(
                              horizontal: 24,
                            ),
                            child: Text(
                              "Belum ada tabungan wajib",
                            ),
                          )
                        : _buildMandatoryCard(
                            context,
                            mandatorySavings.first,
                            akmilDark,
                            emeraldDeep,
                          ),

                    // TABUNGAN TAMBAHAN
                    const Padding(
                      padding: EdgeInsets.fromLTRB(
                        24,
                        32,
                        24,
                        4,
                      ),
                      child: Text(
                        'Tabungan Tambahan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              Color(0xFF334155),
                        ),
                      ),
                    ),

                    _buildOtherAccountsList(
                      context,
                      otherAccounts,
                    ),

                    const SizedBox(height: 30),

                    Padding(
                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      child: _buildAddButton(
                        context,
                        akmilDark,
                      ),
                    ),

                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),

      bottomNavigationBar: AppFooter(
        onHomeTap: () =>
            Navigator.pushReplacementNamed(
          context,
          '/dashboard',
        ),
      ),
    );
  }

  // TOTAL CARD
  Widget _buildModernTotalCard(
    Color primary,
    double total,
  ) {
    return Container(
      margin:
          const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [

          Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [

              Icon(
                Icons
                    .account_balance_wallet_outlined,
                size: 16,
                color: primary,
              ),

              const SizedBox(width: 8),

              const Text(
                'TOTAL SALDO TERKUMPUL',
                style: TextStyle(
                  letterSpacing: 1.2,
                  fontSize: 10,
                  fontWeight:
                      FontWeight.w800,
                  color: Colors.blueGrey,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            formatRupiah(total),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  // TABUNGAN WAJIB
  Widget _buildMandatoryCard(
    BuildContext context,
    Map<String, dynamic> data,
    Color startColor,
    Color endColor,
  ) {
    return Container(
      margin:
          const EdgeInsets.symmetric(horizontal: 24),

      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            startColor,
            endColor,
          ],
        ),
        borderRadius:
            BorderRadius.circular(28),
      ),

      child: Padding(
        padding: const EdgeInsets.all(28),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            const Text(
              'TABUNGAN WAJIB',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              formatRupiah(
                (data['saldo'] ?? 0)
                    .toDouble(),
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        DetailTabunganPage(
                      goal: data,
                    ),
                  ),
                );
              },

              style: ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.white24,
                elevation: 0,
              ),

              child: const Center(
                child: Text(
                  'Cek Detail',
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // LIST TABUNGAN
  Widget _buildOtherAccountsList(
    BuildContext context,
    List<dynamic> data,
  ) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          "Belum ada tabungan tambahan",
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      padding:
          const EdgeInsets.symmetric(horizontal: 24),

      itemCount: data.length,

      itemBuilder: (context, i) {

        final acc = data[i];

        final bool isDarurat =
            acc['nama_tabungan']
                .toString()
                .toLowerCase()
                .contains("darurat");

        return Container(
          margin:
              const EdgeInsets.only(top: 16),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(20),
          ),

          child: ListTile(

            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      DetailTabunganPage(
                    goal: acc,
                  ),
                ),
              );
            },

            leading: Icon(
              isDarurat
                  ? Icons.warning_amber_rounded
                  : Icons.savings_outlined,

              color: isDarurat
                  ? Colors.red
                  : Colors.green,
            ),

            title: Text(
              acc['nama_tabungan'],
              style: const TextStyle(
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            subtitle: Text(
              formatRupiah(
                (acc['saldo'] ?? 0)
                    .toDouble(),
              ),
            ),

            trailing: const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
            ),
          ),
        );
      },
    );
  }

  // BUTTON TAMBAH
  Widget _buildAddButton(
    BuildContext context,
    Color primary,
  ) {
    return OutlinedButton(

      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const TambahTabunganPage(),
          ),
        );
      },

      style: OutlinedButton.styleFrom(
        minimumSize:
            const Size(double.infinity, 55),

        side: BorderSide(
          color: primary,
        ),

        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(16),
        ),
      ),

      child: Text(
        'Tambah Tabungan Baru',
        style: TextStyle(
          color: primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}  