import 'package:flutter/material.dart';

import 'kas_data.dart';

class PengeluaranPage extends StatefulWidget {
  const PengeluaranPage({super.key});

  @override
  State<PengeluaranPage> createState() => _PengeluaranPageState();
}

class _PengeluaranPageState extends State<PengeluaranPage> {
  static const Color primaryBlue = Color(0xFF0080FF);
  static const Color lightBlue = Color(0xFFE5F1FF);

  final judulController = TextEditingController();

  final jumlahController = TextEditingController();

  final keteranganController = TextEditingController();

  DateTime tanggal = DateTime.now();

  Future<void> pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (hasil != null) {
      setState(() {
        tanggal = hasil;
      });
    }
  }

  String formatRupiah(int angka) {
    final value = angka.toString();

    final List<String> parts = [];

    for (
      int i = value.length;
      i > 0;
      i -= 3
    ) {
      final start = (i - 3 < 0) ? 0 : i - 3;

      parts.insert(
        0,
        value.substring(
          start,
          i,
        ),
      );
    }

    return 'Rp ${parts.join('.')}';
  }

  Future<void> simpan() async {
    final judul = judulController.text.trim();

    final jumlah = int.tryParse(
      jumlahController.text.trim(),
    );

    final keterangan = keteranganController.text.trim();

    if (judul.isEmpty ||
        jumlah == null ||
        jumlah <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Judul dan jumlah pengeluaran harus diisi dengan benar.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (jumlah > KasData.saldo) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            'Saldo tidak mencukupi. Saldo saat ini ${formatRupiah(KasData.saldo)}.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await KasData.tambahTransaksi(
      Transaksi(
        jenis: 'pengeluaran',
        judul: judul,
        jumlah: jumlah,
        keterangan: keterangan,
        tanggal: tanggal,
      ),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      const SnackBar(
        content: Text(
          'Pengeluaran berhasil disimpan.',
        ),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    judulController.dispose();
    jumlahController.dispose();
    keteranganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengeluaran',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tambah Pengeluaran',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 6,
            ),

            Text(
              'Catat uang yang digunakan dari kas organisasi.',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: primaryBlue,
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Saldo Saat Ini',
                          style: TextStyle(
                            color: primaryBlue,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(
                          height: 3,
                        ),
                        Text(
                          formatRupiah(
                            KasData.saldo,
                          ),
                          style: TextStyle(
                            color: Colors.blue.shade900,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 20,
            ),

            TextField(
              controller: judulController,
              decoration: InputDecoration(
                labelText: 'Keperluan',
                hintText: 'Contoh: Konsumsi rapat',
                prefixIcon: const Icon(
                  Icons.shopping_cart_outlined,
                  color: primaryBlue,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: primaryBlue,
                    width: 2,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            TextField(
              controller: jumlahController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah',
                hintText: 'Contoh: 50000',
                prefixIcon: const Icon(
                  Icons.payments_outlined,
                  color: primaryBlue,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: primaryBlue,
                    width: 2,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            InkWell(
              onTap: pilihTanggal,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tanggal',
                  prefixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    color: primaryBlue,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  '${tanggal.day.toString().padLeft(2, '0')}/${tanggal.month.toString().padLeft(2, '0')}/${tanggal.year}',
                ),
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            TextField(
              controller: keteranganController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Keterangan',
                hintText:
                    'Tambahkan keterangan jika diperlukan',
                prefixIcon: const Icon(
                  Icons.notes_outlined,
                  color: primaryBlue,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: primaryBlue,
                    width: 2,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'SIMPAN PENGELUARAN',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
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