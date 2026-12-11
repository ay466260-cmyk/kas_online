import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'kas_data.dart';

class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  static const Color primaryBlue = Color(0xFF0080FF);
  static const Color lightBlue = Color(0xFFE5F1FF);

  String formatRupiah(int angka) {
    final value = angka.abs().toString();

    final List<String> parts = [];

    for (int i = value.length; i > 0; i -= 3) {
      final start = (i - 3 < 0) ? 0 : i - 3;

      parts.insert(
        0,
        value.substring(
          start,
          i,
        ),
      );
    }

    return angka < 0
        ? '-Rp ${parts.join('.')}'
        : 'Rp ${parts.join('.')}';
  }

  String formatTanggal(DateTime tanggal) {
    return '${tanggal.day.toString().padLeft(2, '0')}/'
        '${tanggal.month.toString().padLeft(2, '0')}/'
        '${tanggal.year}';
  }

  Future<pw.Document> generatePdf() async {
    final organisasi = KasData.organisasiAktif;

    final pdf = pw.Document();

    if (organisasi == null) {
      return pdf;
    }

    // =========================================================
    // FONT PDF
    // =========================================================

    final times = pw.Font.times();
    final timesBold = pw.Font.timesBold();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(35),

        // =====================================================
        // FOOTER
        // =====================================================

        footer: (context) {
          return pw.Center(
            child: pw.Text(
              'Laporan Keuangan ${organisasi.nama}',
              style: pw.TextStyle(
                font: times,
                fontSize: 8,
              ),
            ),
          );
        },

        build: (context) {
          return [
            // =================================================
            // HEADER LAPORAN
            // =================================================

            pw.Center(
              child: pw.Text(
                organisasi.nama,
                style: pw.TextStyle(
                  font: timesBold,
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(
              height: 5,
            ),

            pw.Center(
              child: pw.Text(
                'SISTEM PENGELOLAAN KEUANGAN',
                style: pw.TextStyle(
                  font: times,
                  fontSize: 10,
                ),
              ),
            ),

            pw.SizedBox(
              height: 4,
            ),

            pw.Center(
              child: pw.Text(
                'LAPORAN KEUANGAN',
                style: pw.TextStyle(
                  font: timesBold,
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(
              height: 3,
            ),

            pw.Center(
              child: pw.Text(
                'FIMALE',
                style: pw.TextStyle(
                  font: times,
                  fontSize: 10,
                ),
              ),
            ),

            pw.SizedBox(
              height: 20,
            ),

            pw.Divider(),

            pw.SizedBox(
              height: 12,
            ),

            // =================================================
            // INFORMASI ORGANISASI
            // =================================================

            pw.Table(
              columnWidths: {
                0: const pw.FlexColumnWidth(1),
                1: const pw.FlexColumnWidth(2),
              },
              children: [
                _infoRow(
                  'Organisasi',
                  organisasi.nama,
                  times,
                  timesBold,
                ),
                _infoRow(
                  'Bank / E-Wallet',
                  organisasi.provider,
                  times,
                  timesBold,
                ),
                _infoRow(
                  'Atas Nama',
                  organisasi.atasNama,
                  times,
                  timesBold,
                ),
                _infoRow(
                  'Nomor Rekening',
                  organisasi.nomorRekening,
                  times,
                  timesBold,
                ),
                _infoRow(
                  'Tanggal Cetak',
                  formatTanggal(
                    DateTime.now(),
                  ),
                  times,
                  timesBold,
                ),
                _infoRow(
                  'Jumlah Transaksi',
                  '${organisasi.transaksi.length} transaksi',
                  times,
                  timesBold,
                ),
              ],
            ),

            pw.SizedBox(
              height: 20,
            ),

            // =================================================
            // RINGKASAN KEUANGAN
            // =================================================

            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(
                  color: PdfColors.blue400,
                ),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                children: [
                  _summaryRow(
                    'Total Pemasukan',
                    formatRupiah(
                      organisasi.totalPemasukan,
                    ),
                    times,
                    timesBold,
                  ),

                  pw.SizedBox(
                    height: 8,
                  ),

                  _summaryRow(
                    'Total Pengeluaran',
                    formatRupiah(
                      organisasi.totalPengeluaran,
                    ),
                    times,
                    timesBold,
                  ),

                  pw.Divider(),

                  _summaryRow(
                    'Saldo Akhir',
                    formatRupiah(
                      organisasi.saldo,
                    ),
                    times,
                    timesBold,
                    bold: true,
                  ),
                ],
              ),
            ),

            pw.SizedBox(
              height: 22,
            ),

            // =================================================
            // DETAIL TRANSAKSI
            // =================================================

            pw.Text(
              'Detail Transaksi',
              style: pw.TextStyle(
                font: timesBold,
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(
              height: 10,
            ),

            if (organisasi.transaksi.isEmpty)
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                child: pw.Center(
                  child: pw.Text(
                    'Belum ada transaksi.',
                    style: pw.TextStyle(
                      font: times,
                    ),
                  ),
                ),
              )
            else
              pw.TableHelper.fromTextArray(
                headers: [
                  'No',
                  'Tanggal',
                  'Jenis',
                  'Judul',
                  'Keterangan',
                  'Jumlah',
                ],
                data: List.generate(
                  organisasi.transaksi.length,
                  (index) {
                    final item =
                        organisasi.transaksi[index];

                    return [
                      '${index + 1}',
                      formatTanggal(
                        item.tanggal,
                      ),
                      item.jenis == 'pemasukan'
                          ? 'Pemasukan'
                          : 'Pengeluaran',
                      item.judul,
                      item.keterangan,
                      formatRupiah(
                        item.jumlah,
                      ),
                    ];
                  },
                ),

                headerStyle: pw.TextStyle(
                  font: timesBold,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 8,
                  color: PdfColors.white,
                ),

                cellStyle: pw.TextStyle(
                  font: times,
                  fontSize: 7,
                ),

                cellAlignment:
                    pw.Alignment.centerLeft,

                headerDecoration:
                    const pw.BoxDecoration(
                  color: PdfColors.blue,
                ),

                border: pw.TableBorder.all(
                  color: PdfColors.grey400,
                  width: 0.5,
                ),

                cellPadding:
                    const pw.EdgeInsets.all(5),
              ),

            pw.SizedBox(
              height: 30,
            ),

            // =================================================
            // PERNYATAAN
            // =================================================

            pw.Text(
              'Pernyataan',
              style: pw.TextStyle(
                font: timesBold,
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
            ),

            pw.SizedBox(
              height: 7,
            ),

            pw.Text(
              'Laporan ini merupakan ringkasan transaksi keuangan ${organisasi.nama} yang tercatat pada sistem pengelolaan keuangan.',
              style: pw.TextStyle(
                font: times,
                fontSize: 9,
                lineSpacing: 2,
              ),
            ),

            pw.SizedBox(
              height: 45,
            ),

            // =================================================
            // TANDA TANGAN
            // =================================================

            pw.Row(
              mainAxisAlignment:
                  pw.MainAxisAlignment.spaceAround,
              crossAxisAlignment:
                  pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  children: [
                    pw.Text(
                      organisasi.nama,
                      style: pw.TextStyle(
                        font: timesBold,
                        fontSize: 9,
                        fontWeight:
                            pw.FontWeight.bold,
                      ),
                    ),

                    pw.SizedBox(
                      height: 55,
                    ),

                    pw.Container(
                      width: 120,
                      child: pw.Divider(),
                    ),

                    pw.Text(
                      'Bendahara',
                      style: pw.TextStyle(
                        font: times,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ];
        },
      ),
    );

    return pdf;
  }

  // ===========================================================
  // INFO ROW
  // ===========================================================

  pw.TableRow _infoRow(
    String label,
    String value,
    pw.Font times,
    pw.Font timesBold,
  ) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(
            vertical: 3,
          ),
          child: pw.Text(
            label,
            style: pw.TextStyle(
              font: timesBold,
              fontWeight: pw.FontWeight.bold,
              fontSize: 9,
            ),
          ),
        ),

        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(
            vertical: 3,
          ),
          child: pw.Text(
            value,
            style: pw.TextStyle(
              font: times,
              fontSize: 9,
            ),
          ),
        ),
      ],
    );
  }

  // ===========================================================
  // SUMMARY ROW
  // ===========================================================

  pw.Widget _summaryRow(
    String label,
    String value,
    pw.Font times,
    pw.Font timesBold, {
    bool bold = false,
  }) {
    return pw.Row(
      mainAxisAlignment:
          pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            font: bold ? timesBold : times,
            fontSize: 10,
            fontWeight: bold
                ? pw.FontWeight.bold
                : pw.FontWeight.normal,
          ),
        ),

        pw.Text(
          value,
          style: pw.TextStyle(
            font: bold ? timesBold : times,
            fontSize: 10,
            fontWeight: bold
                ? pw.FontWeight.bold
                : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }

  // ===========================================================
  // TAMPILAN HALAMAN LAPORAN
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    final organisasi = KasData.organisasiAktif;

    if (organisasi == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'Laporan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text(
            'Belum ada organisasi aktif.',
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text(
          'Laporan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // =====================================================
          // HEADER LAPORAN
          // =====================================================

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: const BoxDecoration(
                    color: lightBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: primaryBlue,
                    size: 32,
                  ),
                ),

                const SizedBox(
                  height: 15,
                ),

                const Text(
                  'Laporan Keuangan',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                Text(
                  'Ringkasan keuangan ${organisasi.nama}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          // =====================================================
          // RINGKASAN
          // =====================================================

          _buildReportSummary(
            organisasi,
          ),

          const SizedBox(
            height: 16,
          ),

          // =====================================================
          // ISI LAPORAN
          // =====================================================

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Isi Laporan',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 15,
                ),

                _reportInfo(
                  Icons.account_balance_wallet_outlined,
                  'Organisasi',
                  organisasi.nama,
                ),

                _reportInfo(
                  Icons.account_balance_outlined,
                  'Provider',
                  organisasi.provider,
                ),

                _reportInfo(
                  Icons.receipt_long_outlined,
                  'Transaksi',
                  '${organisasi.transaksi.length} transaksi',
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 25,
          ),

          // =====================================================
          // TOMBOL PDF
          // =====================================================

          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () async {
                final pdf = await generatePdf();

                await Printing.layoutPdf(
                  onLayout: (format) async =>
                      pdf.save(),
                );
              },
              icon: const Icon(
                Icons.print_outlined,
              ),
              label: const Text(
                'CETAK / SIMPAN PDF',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // SUMMARY HALAMAN
  // ===========================================================

  Widget _buildReportSummary(
    Organisasi organisasi,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _summaryBox(
                'Pemasukan',
                formatRupiah(
                  organisasi.totalPemasukan,
                ),
                Colors.green,
              ),
            ),

            const SizedBox(
              width: 12,
            ),

            Expanded(
              child: _summaryBox(
                'Pengeluaran',
                formatRupiah(
                  organisasi.totalPengeluaran,
                ),
                Colors.red,
              ),
            ),
          ],
        ),

        const SizedBox(
          height: 12,
        ),

        _summaryBox(
          'Saldo Akhir',
          formatRupiah(
            organisasi.saldo,
          ),
          primaryBlue,
        ),
      ],
    );
  }

  // ===========================================================
  // SUMMARY BOX
  // ===========================================================

  Widget _summaryBox(
    String title,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),

          const SizedBox(
            height: 7,
          ),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // REPORT INFO
  // ===========================================================

  Widget _reportInfo(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 13,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 21,
            color: primaryBlue,
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}