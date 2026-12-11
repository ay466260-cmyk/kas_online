import 'package:flutter/material.dart';
import 'kas_data.dart';
import 'dashboard.dart';
import 'login.dart';

class OrganisasiPage extends StatefulWidget {
  const OrganisasiPage({super.key});

  @override
  State<OrganisasiPage> createState() =>
      _OrganisasiPageState();
}

class _OrganisasiPageState
    extends State<OrganisasiPage> {
  final List<Map<String, dynamic>>
      providerList = [
    {
      'nama': 'DANA',
      'warna': const Color(0xFF1683FF),
      'icon': Icons.account_balance_wallet,
    },
    {
      'nama': 'Bank Jago',
      'warna': const Color(0xFFFFB800),
      'icon': Icons.account_balance,
    },
    {
      'nama': 'BRImo',
      'warna': const Color(0xFF0066CC),
      'icon': Icons.account_balance,
    },
    {
      'nama': 'GoPay',
      'warna': const Color(0xFF00AFAF),
      'icon': Icons.account_balance_wallet,
    },
    {
      'nama': 'OVO',
      'warna': const Color(0xFF5A2D82),
      'icon': Icons.account_balance_wallet,
    },
    {
      'nama': 'ShopeePay',
      'warna': const Color(0xFFEE4D2D),
      'icon': Icons.account_balance_wallet,
    },
    {
      'nama': 'BCA',
      'warna': const Color(0xFF0066AE),
      'icon': Icons.account_balance,
    },
    {
      'nama': 'BRI',
      'warna': const Color(0xFF0057B8),
      'icon': Icons.account_balance,
    },
    {
      'nama': 'Mandiri',
      'warna': const Color(0xFF003B70),
      'icon': Icons.account_balance,
    },
    {
      'nama': 'BNI',
      'warna': const Color(0xFFF58220),
      'icon': Icons.account_balance,
    },
    {
      'nama': 'Lainnya',
      'warna': const Color(0xFF455A64),
      'icon': Icons.wallet,
    },
  ];

  Map<String, dynamic> _getProviderData(
    String provider,
  ) {
    return providerList.firstWhere(
      (item) => item['nama'] == provider,
      orElse: () => providerList.last,
    );
  }

  Color _getProviderColor(
    String provider,
  ) {
    return _getProviderData(provider)['warna']
        as Color;
  }

Future<void> _bukaKas(Organisasi item) async {
  await KasData.pilihOrganisasi(item.id);

  if (!mounted) {
    return;
  }

  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => const DashboardPage(),
    ),
  );
}

  String _getProviderText(
    String provider,
  ) {
    switch (provider) {
      case 'DANA':
        return 'DANA';
      case 'Bank Jago':
        return 'JAGO';
      case 'BRImo':
        return 'BRImo';
      case 'GoPay':
        return 'GoPay';
      case 'OVO':
        return 'OVO';
      case 'ShopeePay':
        return 'SPay';
      case 'BCA':
        return 'BCA';
      case 'BRI':
        return 'BRI';
      case 'Mandiri':
        return 'MANDIRI';
      case 'BNI':
        return 'BNI';
      default:
        return '';
    }
  }

  Widget _buildProviderLogo(
    String provider,
    Color cardColor,
  ) {
    final providerData =
        _getProviderData(provider);

    final IconData icon =
        providerData['icon'] as IconData;

    final String teks =
        _getProviderText(provider);

    return Container(
      width: 52,
      height: 40,
      padding:
          const EdgeInsets.symmetric(
        horizontal: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(
          0.96,
        ),
        borderRadius:
            BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              0.12,
            ),
            blurRadius: 8,
            offset:
                const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: teks.isNotEmpty
            ? FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  teks,
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    color: cardColor,
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
              )
            : Icon(
                icon,
                color: cardColor,
                size: 23,
              ),
      ),
    );
  }

Widget _buildDigitalCard(
  Organisasi item,
) {
  final bool isAktif =
      KasData.organisasiAktifId == item.id;

  final Color cardColor =
      _getProviderColor(item.provider);

  return Padding(
    padding: const EdgeInsets.fromLTRB(
      14,
      10,
      14,
      10,
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          _bukaKas(item);
        },
        onLongPress: () {
          _showMenu(item);
        },
        child: Container(
          height: 185,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                cardColor,
                Color.lerp(
                  cardColor,
                  Colors.black,
                  0.18,
                )!,
              ],
            ),
            border: isAktif
                ? Border.all(
                    color: Colors.white.withOpacity(0.75),
                    width: 2,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: cardColor.withOpacity(0.25),
                blurRadius: 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Corak gelombang halus
              Positioned(
                right: -45,
                top: -55,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.10),
                  ),
                ),
              ),

              Positioned(
                right: -75,
                bottom: -95,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.07),
                  ),
                ),
              ),

              Positioned(
                left: -80,
                bottom: -120,
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.07),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(
                  18,
                  16,
                  14,
                  14,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildProviderLogo(
                          item.provider,
                          cardColor,
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Text(
                            item.nama,
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight:
                                  FontWeight.w800,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        InkWell(
                          borderRadius:
                              BorderRadius.circular(30),
                          onTap: () {
                            _showMenu(item);
                          },
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(0.14),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.more_vert,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    Row(
                      children: [
                        Text(
                          item.provider,
                          style: TextStyle(
                            color: Colors.white
                                .withOpacity(0.85),
                            fontSize: 12,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),

                        const Spacer(),

                        if (isAktif)
                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(0.16),
                              borderRadius:
                                  BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize:
                                  MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Aktif',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Container(
                      height: 1,
                      color: Colors.white
                          .withOpacity(0.22),
                    ),

                    const SizedBox(height: 9),

                    Row(
                      children: [
                        Text(
                          'Ketuk untuk membuka kas',
                          style: TextStyle(
                            color: Colors.white
                                .withOpacity(0.82),
                            fontSize: 11,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 17,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  void _showMenu(
    Organisasi item,
  ) {
    showModalBottomSheet(
      context: context,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.all(20),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                Container(
                  width: 45,
                  height: 5,
                  decoration:
                      BoxDecoration(
                    color:
                        Colors.grey.shade300,
                    borderRadius:
                        BorderRadius.circular(
                      20,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                Text(
                  item.nama,
                  textAlign:
                      TextAlign.center,
                  style:
                      const TextStyle(
                    fontSize: 19,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                ListTile(
                  leading: const Icon(
                    Icons.edit_outlined,
                  ),
                  title:
                      const Text(
                    'Ubah Nama Kas',
                  ),
                  onTap: () {
                    Navigator.pop(
                      context,
                    );
                    _showRenameDialog(
                      item,
                    );
                  },
                ),

                ListTile(
                  leading: const Icon(
                    Icons
                        .delete_outline,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'Hapus Kas',
                    style: TextStyle(
                      color: Colors.red,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(
                      context,
                    );
                    _showDeleteDialog(
                      item,
                    );
                  },
                ),

                const SizedBox(
                  height: 8,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRenameDialog(
    Organisasi item,
  ) {
    final controller =
        TextEditingController(
      text: item.nama,
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title:
              const Text(
            'Ubah Nama Kas',
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration:
                const InputDecoration(
              labelText:
                  'Nama organisasi',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                context,
              ),
              child:
                  const Text(
                'Batal',
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final nama =
                    controller.text
                        .trim();

                if (nama.isEmpty) {
                  return;
                }

                await KasData
                    .ubahNamaOrganisasi(
                  item.id,
                  nama,
                );

                if (!mounted) return;

                Navigator.pop(
                  context,
                );

                setState(() {});

                ScaffoldMessenger
                    .of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Nama kas berhasil diubah.',
                    ),
                  ),
                );
              },
              child:
                  const Text(
                'Simpan',
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog(
    Organisasi item,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title:
              const Text(
            'Hapus Kas?',
          ),
          content:
              Text(
            'Kas "${item.nama}" beserta seluruh data transaksinya akan dihapus.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                context,
              ),
              child:
                  const Text(
                'Batal',
              ),
            ),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.red,
                foregroundColor:
                    Colors.white,
              ),
              onPressed: () async {
                await KasData
                    .hapusOrganisasi(
                  item.id,
                );

                if (!mounted) return;

                Navigator.pop(
                  context,
                );

                setState(() {});

                ScaffoldMessenger
                    .of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Kas berhasil dihapus.',
                    ),
                  ),
                );
              },
              child:
                  const Text(
                'Hapus',
              ),
            ),
          ],
        );
      },
    );
  }

  void _showAddDialog() {
    final namaController =
        TextEditingController();

    final rekeningController =
        TextEditingController();

    final atasNamaController =
        TextEditingController();

    String selectedProvider =
        'DANA';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder:
              (context, setDialogState) {
            return AlertDialog(
              title:
                  const Text(
                'Tambah Kas Organisasi',
                style: TextStyle(
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
              content:
                  SingleChildScrollView(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<
                        String>(
                      value:
                          selectedProvider,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Bank / E-Wallet',
                        prefixIcon:
                            Icon(
                          Icons
                              .account_balance_wallet_outlined,
                        ),
                      ),
                      items:
                          providerList
                              .map(
                        (item) {
                          return DropdownMenuItem<
                              String>(
                            value:
                                item['nama']
                                    as String,
                            child:
                                Text(
                              item['nama']
                                  as String,
                            ),
                          );
                        },
                      ).toList(),
                      onChanged:
                          (value) {
                        if (value ==
                            null) {
                          return;
                        }

                        setDialogState(
                          () {
                            selectedProvider =
                                value;
                          },
                        );
                      },
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    TextField(
                      controller:
                          namaController,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Nama Kas / Organisasi',
                        prefixIcon:
                            Icon(
                          Icons.groups_outlined,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    TextField(
                      controller:
                          rekeningController,
                      keyboardType:
                          TextInputType
                              .number,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Nomor Rekening / E-Wallet',
                        prefixIcon:
                            Icon(
                          Icons
                              .credit_card_outlined,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    TextField(
                      controller:
                          atasNamaController,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Atas Nama',
                        prefixIcon:
                            Icon(
                          Icons.person_outline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(
                    dialogContext,
                  ),
                  child:
                      const Text(
                    'Batal',
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      () async {
                    final nama =
                        namaController
                            .text
                            .trim();

                    final rekening =
                        rekeningController
                            .text
                            .trim();

                    final atasNama =
                        atasNamaController
                            .text
                            .trim();

                    if (nama.isEmpty ||
                        rekening.isEmpty ||
                        atasNama.isEmpty) {
                      ScaffoldMessenger
                          .of(
                        context,
                      ).showSnackBar(
                        const SnackBar(
                          content:
                              Text(
                            'Semua data harus diisi.',
                          ),
                          backgroundColor:
                              Colors.red,
                        ),
                      );
                      return;
                    }

                    await KasData
                        .tambahOrganisasi(
                      nama: nama,
                      provider:
                          selectedProvider,
                      nomorRekening:
                          rekening,
                      atasNama:
                          atasNama,
                    );

                    if (!mounted) return;

                    Navigator.pop(
                      dialogContext,
                    );

                    setState(() {});

                    ScaffoldMessenger
                        .of(context)
                        .showSnackBar(
                      const SnackBar(
                        content:
                            Text(
                          'Kas berhasil ditambahkan.',
                        ),
                      ),
                    );
                  },
                  child:
                      const Text(
                    'Tambah',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration:
                  BoxDecoration(
                color:
                    Colors.green.shade50,
                shape:
                    BoxShape.circle,
              ),
              child: Icon(
                Icons
                    .account_balance_wallet_outlined,
                size: 48,
                color:
                    Colors.green.shade700,
              ),
            ),

            const SizedBox(
              height: 22,
            ),

            const Text(
              'Belum Ada Kas',
              style:
                  TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              'Tambahkan kas organisasi untuk mulai mengelola pemasukan dan pengeluaran.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Colors.grey.shade600,
                height: 1.5,
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            ElevatedButton.icon(
              onPressed:
                  _showAddDialog,
              icon: const Icon(
                Icons.add,
              ),
              label:
                  const Text(
                'Tambah Kas',
              ),
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.green.shade700,
                foregroundColor:
                    Colors.white,
                padding:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor:
           const Color(0xFF0080FF),
        foregroundColor:
            Colors.white,
        title:
            const Text(
          'Kas Saya',
          style: TextStyle(
            fontWeight:
                FontWeight.bold,
          ),
        ),
actions: [
  IconButton(
    tooltip: 'Logout',
    onPressed: () {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
        (route) => false,
      );
    },
    icon: const Icon(
      Icons.logout_rounded,
    ),
  ),
],
      ),
      body: KasData.organisasi.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: () async {
                await KasData
                    .loadData();

                if (mounted) {
                  setState(() {});
                }
              },
              child:
                  ListView(
                padding:
                    const EdgeInsets
                        .fromLTRB(
                  0,
                  22,
                  0,
                  30,
                ),
                children: [
                  const Padding(
                    padding:
                        EdgeInsets
                            .symmetric(
                      horizontal: 22,
                    ),
                    child: Text(
                      'Kas Organisasi Saya',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Padding(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 22,
                    ),
                    child: Text(
                      'Pilih kas yang ingin kamu kelola',
                      style:
                          TextStyle(
                        color: Colors
                            .grey
                            .shade600,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  ...KasData
                      .organisasi
                      .map(
                    (item) =>
                        _buildDigitalCard(
                      item,
                    ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Padding(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 20,
                    ),
                    child:
                        OutlinedButton.icon(
                      onPressed:
                          _showAddDialog,
                      icon:
                          const Icon(
                        Icons.add,
                      ),
                      label:
                          const Text(
                        'Tambah Kas Baru',
                      ),
                      style:
                          OutlinedButton
                              .styleFrom(
                        foregroundColor:
    const Color(0xFF0080FF),
                        side:
                            BorderSide(
                      color: const Color(0xFF0080FF),
                        ),
                        padding:
                            const EdgeInsets
                                .symmetric(
                          vertical: 14,
                        ),
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                            14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}