import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'organisasi.dart';
import 'buat_akun.dart';
import 'kas_data.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const Color primaryBlue = Color(0xFF0080FF);

  final TextEditingController usernameController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;

  // ==========================================
  // LOGIN
  // ==========================================

  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Username dan password harus diisi.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();

    List<Map<String, dynamic>> daftarAkun = [];

    // ==========================================
    // AMBIL DAFTAR AKUN
    // ==========================================

    final String? dataAkun =
        prefs.getString('daftarAkun');

    if (dataAkun != null) {
      try {
        final List<dynamic> data =
            jsonDecode(dataAkun);

        daftarAkun = data
            .map(
              (item) =>
                  Map<String, dynamic>.from(item),
            )
            .toList();
      } catch (e) {
        daftarAkun = [];
      }
    }

    // ==========================================
    // CEK AKUN LAMA
    // ==========================================

    if (daftarAkun.isEmpty) {
      final usernameLama =
          prefs.getString('username');

      final passwordLama =
          prefs.getString('password');

      final emailLama =
          prefs.getString('email');

      if (usernameLama != null &&
          passwordLama != null &&
          usernameLama.isNotEmpty &&
          passwordLama.isNotEmpty) {
        daftarAkun.add({
          'email': emailLama ?? '',
          'username': usernameLama,
          'password': passwordLama,
        });
      }
    }

    // ==========================================
    // CARI AKUN
    // ==========================================

    Map<String, dynamic>? akunDitemukan;

    for (final akun in daftarAkun) {
      final usernameAkun =
          akun['username']?.toString() ?? '';

      final passwordAkun =
          akun['password']?.toString() ?? '';

      if (usernameAkun.toLowerCase() ==
              username.toLowerCase() &&
          passwordAkun == password) {
        akunDitemukan = akun;
        break;
      }
    }

    // ==========================================
    // LOGIN BERHASIL
    // ==========================================

    if (akunDitemukan != null) {
      KasData.usernameAktif = username;

      // Simpan akun yang sedang login
      await prefs.setString(
        'usernameAktif',
        username,
      );

      // Load data organisasi milik akun tersebut
      await KasData.loadData();

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const OrganisasiPage(),
        ),
      );

      return;
    }

    // ==========================================
    // LOGIN GAGAL
    // ==========================================

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Username atau password salah.',
        ),
        backgroundColor: Colors.red,
      ),
    );
  }

  // ==========================================
  // BUAT AKUN
  // ==========================================

  Future<void> bukaBuatAkun() async {
    // Bersihkan input login sebelum membuka
    // halaman buat akun.
    usernameController.clear();
    passwordController.clear();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BuatAkunPage(),
      ),
    );

    // Pastikan kolom login tetap kosong
    // setelah kembali dari halaman buat akun.
    if (mounted) {
      usernameController.clear();
      passwordController.clear();

      setState(() {});
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ==========================================
  // UI
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 430,
            ),

            child: Card(
              elevation: 8,
              shadowColor:
                  Colors.black.withOpacity(0.12),
              shape: RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(24),
              ),

              child: Padding(
                padding: const EdgeInsets.all(28),

                child: Column(
                  children: [
                    // ==================================
                    // LOGO
                    // ==================================

                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: primaryBlue,
                        borderRadius:
                            BorderRadius.circular(22),
                      ),

                      child: const Icon(
                        Icons
                            .account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ==================================
                    // NAMA APLIKASI
                    // ==================================

                    const Text(
                      'FIMALE',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // ==================================
                    // USERNAME
                    // ==================================

                    TextField(
                      controller:
                          usernameController,

                      decoration: InputDecoration(
                        labelText: 'Username',

                        prefixIcon: const Icon(
                          Icons.person_outline,
                          color: primaryBlue,
                        ),

                        focusedBorder:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            14,
                          ),
                          borderSide:
                              const BorderSide(
                            color: primaryBlue,
                            width: 2,
                          ),
                        ),

                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            14,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ==================================
                    // PASSWORD
                    // ==================================

                    TextField(
                      controller:
                          passwordController,

                      obscureText:
                          obscurePassword,

                      onSubmitted: (_) => login(),

                      decoration: InputDecoration(
                        labelText: 'Password',

                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: primaryBlue,
                        ),

                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              obscurePassword =
                                  !obscurePassword;
                            });
                          },

                          icon: Icon(
                            obscurePassword
                                ? Icons
                                    .visibility_off_outlined
                                : Icons
                                    .visibility_outlined,
                            color: primaryBlue,
                          ),
                        ),

                        focusedBorder:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            14,
                          ),
                          borderSide:
                              const BorderSide(
                            color: primaryBlue,
                            width: 2,
                          ),
                        ),

                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            14,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ==================================
                    // MASUK
                    // ==================================

                    SizedBox(
                      width: double.infinity,
                      height: 52,

                      child: ElevatedButton(
                        onPressed:
                            isLoading ? null : login,

                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              primaryBlue,
                          foregroundColor:
                              Colors.white,
                          elevation: 0,

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              14,
                            ),
                          ),
                        ),

                        child: isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,

                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'MASUK',
                                style: TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // ==================================
                    // BUAT AKUN
                    // ==================================

                    SizedBox(
                      width: double.infinity,
                      height: 48,

                      child: OutlinedButton(
                        onPressed: bukaBuatAkun,

                        style:
                            OutlinedButton.styleFrom(
                          foregroundColor:
                              primaryBlue,

                          side:
                              const BorderSide(
                            color: primaryBlue,
                          ),

                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              14,
                            ),
                          ),
                        ),

                        child: const Text(
                          'BUAT AKUN',
                          style: TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}