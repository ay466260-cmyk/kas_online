import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Transaksi {
  final String jenis;
  final String judul;
  final int jumlah;
  final String keterangan;
  final DateTime tanggal;

  Transaksi({
    required this.jenis,
    required this.judul,
    required this.jumlah,
    required this.keterangan,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'jenis': jenis,
      'judul': judul,
      'jumlah': jumlah,
      'keterangan': keterangan,
      'tanggal': tanggal.toIso8601String(),
    };
  }

  factory Transaksi.fromMap(Map<String, dynamic> map) {
    return Transaksi(
      jenis: map['jenis'] ?? '',
      judul: map['judul'] ?? '',
      jumlah: map['jumlah'] ?? 0,
      keterangan: map['keterangan'] ?? '',
      tanggal: DateTime.parse(map['tanggal']),
    );
  }
}

class Organisasi {
  final String id;
  final String nama;
  final String provider;
  final String nomorRekening;
  final String atasNama;
  final List<Transaksi> transaksi;

  Organisasi({
    required this.id,
    required this.nama,
    required this.provider,
    required this.nomorRekening,
    required this.atasNama,
    required this.transaksi,
  });

  int get totalPemasukan {
    return transaksi
        .where((item) => item.jenis == 'pemasukan')
        .fold(
          0,
          (total, item) => total + item.jumlah,
        );
  }

  int get totalPengeluaran {
    return transaksi
        .where((item) => item.jenis == 'pengeluaran')
        .fold(
          0,
          (total, item) => total + item.jumlah,
        );
  }

  int get saldo {
    return totalPemasukan - totalPengeluaran;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'provider': provider,
      'nomorRekening': nomorRekening,
      'atasNama': atasNama,
      'transaksi': transaksi.map((item) => item.toMap()).toList(),
    };
  }

  factory Organisasi.fromMap(Map<String, dynamic> map) {
    final List<dynamic> dataTransaksi = map['transaksi'] ?? [];

    return Organisasi(
      id: map['id'] ?? '',
      nama: map['nama'] ?? '',
      provider: map['provider'] ?? '',
      nomorRekening: map['nomorRekening'] ?? '',
      atasNama: map['atasNama'] ?? '',
      transaksi: dataTransaksi
          .map(
            (item) => Transaksi.fromMap(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }
}

class KasData {
  static final List<Organisasi> organisasi = [];

  static String? organisasiAktifId;

  // ==============================
  // AKUN YANG SEDANG LOGIN
  // ==============================

  static String? usernameAktif;

  // ==============================
  // ORGANISASI AKTIF
  // ==============================

  static Organisasi? get organisasiAktif {
    if (organisasiAktifId == null) {
      return null;
    }

    try {
      return organisasi.firstWhere(
        (item) => item.id == organisasiAktifId,
      );
    } catch (e) {
      return null;
    }
  }

  // ==============================
  // LOAD DATA SESUAI AKUN
  // ==============================

  static Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // Jangan langsung mengganti usernameAktif
    // jika username sudah ditentukan oleh proses login.
    if (usernameAktif == null ||
        usernameAktif!.trim().isEmpty) {
      usernameAktif =
          prefs.getString('usernameAktif');
    }

    if (usernameAktif == null ||
        usernameAktif!.trim().isEmpty) {
      organisasi.clear();
      organisasiAktifId = null;
      return;
    }

    final dataKey =
        'organisasi_${usernameAktif!.trim()}';

    final String? data = prefs.getString(dataKey);

    organisasi.clear();

    if (data == null) {
      organisasiAktifId = null;
      return;
    }

    try {
      final List<dynamic> dataList = jsonDecode(data);

      for (var item in dataList) {
        organisasi.add(
          Organisasi.fromMap(
            Map<String, dynamic>.from(item),
          ),
        );
      }

      organisasiAktifId = prefs.getString(
        '${dataKey}_aktif',
      );

      if (organisasiAktifId == null ||
          !organisasi.any(
            (item) => item.id == organisasiAktifId,
          )) {
        if (organisasi.isNotEmpty) {
          organisasiAktifId = organisasi.first.id;

          await prefs.setString(
            '${dataKey}_aktif',
            organisasiAktifId!,
          );
        }
      }
    } catch (e) {
      organisasi.clear();
      organisasiAktifId = null;
    }
  }

  // ==============================
  // SIMPAN DATA SESUAI AKUN
  // ==============================

  static Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    if (usernameAktif == null ||
        usernameAktif!.trim().isEmpty) {
      return;
    }

    final dataKey =
        'organisasi_${usernameAktif!.trim()}';

    final String data = jsonEncode(
      organisasi.map((item) => item.toMap()).toList(),
    );

    await prefs.setString(
      dataKey,
      data,
    );

    if (organisasiAktifId != null) {
      await prefs.setString(
        '${dataKey}_aktif',
        organisasiAktifId!,
      );
    }
  }

  // ==============================
  // TAMBAH ORGANISASI
  // ==============================

  static Future<void> tambahOrganisasi({
    required String nama,
    required String provider,
    required String nomorRekening,
    required String atasNama,
  }) async {
    final organisasiBaru = Organisasi(
      id: DateTime.now()
          .millisecondsSinceEpoch
          .toString(),
      nama: nama,
      provider: provider,
      nomorRekening: nomorRekening,
      atasNama: atasNama,
      transaksi: [],
    );

    organisasi.add(organisasiBaru);

    organisasiAktifId = organisasiBaru.id;

    await saveData();
  }

  // ==============================
  // PILIH ORGANISASI
  // ==============================

  static Future<void> pilihOrganisasi(
    String id,
  ) async {
    organisasiAktifId = id;

    await saveData();
  }

  // ==============================
  // UBAH NAMA ORGANISASI
  // ==============================

  static Future<void> ubahNamaOrganisasi(
    String id,
    String namaBaru,
  ) async {
    final index = organisasi.indexWhere(
      (item) => item.id == id,
    );

    if (index == -1) {
      return;
    }

    final organisasiLama = organisasi[index];

    organisasi[index] = Organisasi(
      id: organisasiLama.id,
      nama: namaBaru,
      provider: organisasiLama.provider,
      nomorRekening: organisasiLama.nomorRekening,
      atasNama: organisasiLama.atasNama,
      transaksi: organisasiLama.transaksi,
    );

    await saveData();
  }

  // ==============================
  // HAPUS ORGANISASI
  // ==============================

  static Future<void> hapusOrganisasi(
    String id,
  ) async {
    organisasi.removeWhere(
      (item) => item.id == id,
    );

    if (organisasiAktifId == id) {
      if (organisasi.isNotEmpty) {
        organisasiAktifId = organisasi.first.id;
      } else {
        organisasiAktifId = null;
      }
    }

    await saveData();
  }

  // ==============================
  // TAMBAH TRANSAKSI
  // ==============================

  static Future<void> tambahTransaksi(
    Transaksi item,
  ) async {
    final aktif = organisasiAktif;

    if (aktif == null) {
      return;
    }

    aktif.transaksi.insert(0, item);

    await saveData();
  }

  // ==============================
  // TOTAL
  // ==============================

  static int get totalPemasukan {
    return organisasiAktif?.totalPemasukan ?? 0;
  }

  static int get totalPengeluaran {
    return organisasiAktif?.totalPengeluaran ?? 0;
  }

  static int get saldo {
    return organisasiAktif?.saldo ?? 0;
  }

  static List<Transaksi> get transaksi {
    return organisasiAktif?.transaksi ?? [];
  }
}