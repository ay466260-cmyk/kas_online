import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'kas_data.dart';
import 'login.dart';
import 'pemasukan.dart';
import 'pengeluaran.dart';
import 'riwayat.dart';
import 'laporan.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() {
    return _DashboardPageState();
  }
}

class _DashboardPageState extends State<DashboardPage> {
  Color _getProviderColor(String provider) {
    switch (provider) {
      case 'DANA':
        return const Color(0xFF1683FF);
      case 'Bank Jago':
        return const Color(0xFFFFB800);
      case 'BRImo':
        return const Color(0xFF0066CC);
      case 'GoPay':
        return const Color(0xFF00AFAF);
      case 'OVO':
        return const Color(0xFF5A2D82);
      case 'ShopeePay':
        return const Color(0xFFEE4D2D);
      case 'BCA':
        return const Color(0xFF0066AE);
      case 'BRI':
        return const Color(0xFF0057B8);
      case 'Mandiri':
        return const Color(0xFF003B70);
      case 'BNI':
        return const Color(0xFFF58220);
      default:
        return const Color(0xFF455A64);
    }
  }

  String formatRupiah(int angka) {
    final String value = angka.toString();
    final StringBuffer result = StringBuffer();

    int count = 0;

    for (int i = value.length - 1; i >= 0; i--) {
      result.write(value[i]);
      count++;

      if (count == 3 && i != 0) {
        result.write('.');
        count = 0;
      }
    }

    return result.toString().split('').reversed.join();
  }

  String formatTanggal(DateTime tanggal) {
    final String hari =
        tanggal.day.toString().padLeft(2, '0');

    final String bulan =
        tanggal.month.toString().padLeft(2, '0');

    final String tahun =
        tanggal.year.toString();

    return '$hari/$bulan/$tahun';
  }

  Widget _buildProviderLogo(
    String provider,
    Color color,
  ) {
    String teks;

    switch (provider) {
      case 'Bank Jago':
        teks = 'JAGO';
        break;
      case 'ShopeePay':
        teks = 'SPay';
        break;
      case 'Mandiri':
        teks = 'MANDIRI';
        break;
      default:
        teks = provider;
    }

    return Container(
      width: 54,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          teks,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildAccountCard(Organisasi organisasi) {
    final Color providerColor =
        _getProviderColor(organisasi.provider);

    return Container(
      margin: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        8,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            providerColor,
            Color.lerp(
              providerColor,
              Colors.black,
              0.22,
            )!,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: providerColor.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildProviderLogo(
                organisasi.provider,
                providerColor,
              ),
              const Spacer(),
              Text(
                organisasi.provider,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Text(
            organisasi.nama,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 22),

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A.n.',
                      style: TextStyle(
                        color:
                            Colors.white.withOpacity(0.7),
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      organisasi.atasNama,
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      organisasi.nomorRekening,
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: TextStyle(
                        color:
                            Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 20),

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.end,
                children: [
                  Text(
                    'SALDO',
                    style: TextStyle(
                      color:
                          Colors.white.withOpacity(0.7),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${formatRupiah(organisasi.saldo)}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius:
                    BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                color: color,
                size: 21,
              ),
            ),

            const SizedBox(height: 13),

            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              'Rp ${formatRupiah(value)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius:
                      BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: Colors.grey.shade500,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentTransaction(
    Transaksi transaksi,
  ) {
    final bool isIncome =
        transaksi.jenis == 'pemasukan';

    final Color color =
        isIncome ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius:
                  BorderRadius.circular(12),
            ),
            child: Icon(
              isIncome
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              color: color,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  transaksi.judul,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatTanggal(transaksi.tanggal),
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Text(
            '${isIncome ? '+' : '-'} Rp ${formatRupiah(transaksi.jumlah)}',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

Future<void> _logout() async {
  final prefs =
      await SharedPreferences.getInstance();

  // Hapus informasi akun yang sedang aktif
  await prefs.remove('usernameAktif');

  // Bersihkan akun aktif dari aplikasi
  KasData.usernameAktif = null;
  KasData.organisasiAktifId = null;
  KasData.organisasi.clear();

  if (!mounted) return;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (_) => const LoginPage(),
    ),
    (route) => false,
  );
}

  Future<void> _openPage(
    Widget page,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final Organisasi? organisasi =
        KasData.organisasiAktif;

    if (organisasi == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
        ),
        body: const Center(
          child: Text(
            'Belum ada kas organisasi yang dipilih.',
          ),
        ),
      );
    }

    final Color providerColor =
        _getProviderColor(organisasi.provider);

    final List<Transaksi> transaksiTerbaru =
        organisasi.transaksi.take(5).toList();

    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F7FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: providerColor,
        foregroundColor: Colors.white,

        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              organisasi.nama,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color:
                    Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(
              Icons.logout_rounded,
            ),
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.only(
          bottom: 30,
        ),
        children: [
          _buildAccountCard(organisasi),

          const SizedBox(height: 12),

          Padding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: Row(
              children: [
                _buildSummaryCard(
                  title: 'Pemasukan',
                  value:
                      organisasi.totalPemasukan,
                  icon:
                      Icons.arrow_downward_rounded,
                  color: Colors.green,
                ),

                const SizedBox(width: 12),

                _buildSummaryCard(
                  title: 'Pengeluaran',
                  value:
                      organisasi.totalPengeluaran,
                  icon:
                      Icons.arrow_upward_rounded,
                  color: Colors.red,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Padding(
            padding:
                EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: Text(
              'Kelola Kas',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: Column(
              children: [
                _buildMenuButton(
                  title: 'Pemasukan',
                  subtitle:
                      'Tambah uang masuk ke kas',
                  icon:
                      Icons.add_circle_outline,
                  color: Colors.green,
                  onTap: () {
                    _openPage(
                      const PemasukanPage(),
                    );
                  },
                ),

                const SizedBox(height: 10),

                _buildMenuButton(
                  title: 'Pengeluaran',
                  subtitle:
                      'Catat uang keluar dari kas',
                  icon:
                      Icons.remove_circle_outline,
                  color: Colors.red,
                  onTap: () {
                    _openPage(
                      const PengeluaranPage(),
                    );
                  },
                ),

                const SizedBox(height: 10),

                _buildMenuButton(
                  title: 'Riwayat',
                  subtitle:
                      'Lihat seluruh transaksi kas',
                  icon:
                      Icons.history_rounded,
                  color: const Color(0xFF0080FF),
                  onTap: () {
                    _openPage(
                      const RiwayatPage(),
                    );
                  },
                ),

                const SizedBox(height: 10),

                _buildMenuButton(
                  title: 'Laporan',
                  subtitle:
                      'Buat laporan kas PDF',
                  icon:
                      Icons.picture_as_pdf_outlined,
                  color: Colors.orange,
                  onTap: () {
                    _openPage(
                      const LaporanPage(),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          Padding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Transaksi Terbaru',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                TextButton(
                  onPressed: () {
                    _openPage(
                      const RiwayatPage(),
                    );
                  },
                  child: const Text(
                    'Lihat Semua',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          if (transaksiTerbaru.isEmpty)
            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Container(
                padding:
                    const EdgeInsets.all(24),
                decoration:
                    BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 42,
                      color:
                          Colors.grey.shade400,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Belum ada transaksi',
                      style: TextStyle(
                        color:
                            Colors.grey.shade600,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Column(
                children:
                    transaksiTerbaru
                        .map(
                          (item) =>
                              _buildRecentTransaction(
                            item,
                          ),
                        )
                        .toList(),
              ),
            ),
        ],
      ),
    );
  }
}