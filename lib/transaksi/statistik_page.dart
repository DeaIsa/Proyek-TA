import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:genzfin/transaksi/providers/transaksi_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class StatistikPage extends StatelessWidget {
  const StatistikPage({super.key});

  @override
  Widget build(BuildContext context) {

    final provider =
        Provider.of<TransaksiProvider>(context);

    // TOTAL PENGELUARAN
    int totalPengeluaran = 0;

    for (var trx in provider.transaksiList) {
      totalPengeluaran += trx.nominal;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Statistik",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child:
            provider.transaksiList.isEmpty

                ? Center(
                    child: Text(
                      "Belum ada data statistik.",
                      style: GoogleFonts.poppins(),
                    ),
                  )

                : Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(
                        "Total Pengeluaran",
                        style: GoogleFonts.poppins(
                          color: Colors.grey.shade600,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        "Rp $totalPengeluaran",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.redAccent,
                        ),
                      ),

                      const SizedBox(height: 20),

                      Expanded(
                        child: ListView.builder(
                          itemCount:
                              provider
                                  .transaksiList
                                  .length,

                          itemBuilder: (
                            context,
                            i,
                          ) {

                            final trx =
                                provider
                                    .transaksiList[i];

                            return ListTile(

                              title: Text(
                                trx.judulTransaksi,
                              ),

                              subtitle: Text(
                                trx.keterangan ?? "-",
                              ),

                              trailing: Text(
                                "Rp ${trx.nominal}",
                                style:
                                    GoogleFonts.poppins(
                                  fontWeight:
                                      FontWeight.w700,
                                  color: Colors.red,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}