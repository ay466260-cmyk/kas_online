import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BuatAkunPage extends StatefulWidget {
  const BuatAkunPage({super.key});

  @override
  State<BuatAkunPage> createState() => _BuatAkunPageState();
}

class _BuatAkunPageState extends State<BuatAkunPage> {
  static const Color primaryBlue = Color(0xFF0080FF);

  final emailController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final konfirmasiController = TextEditingController();

  bool passwordVisible = false;
  bool konfirmasiVisible = false;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    konfirmasiController.dispose();
    super.dispose();
  }

  Future<void> buatAkun() async {
    final email = emailController.text.trim();
    final username = usernameController.text.trim();
    final password = passwordController.text;
    final konfirmasi = konfirmasiController.text;

    if (email.isEmpty ||
        username.isEmpty ||
        password.isEmpty ||
        konfirmasi.isEmpty) {
      _showMessage(
        'Semua data harus diisi.',
        Colors.red,
      );
      return;
    }

    if (!email.contains('@')) {
      _showMessage(
        'Masukkan email yang valid.',
        Colors.red,
      );
      return;
    }

    if (password.length < 5) {
      _showMessage(
        'Password minimal 5 karakter.',
        Colors.red,
      );
      return;
    }

    if (password != konfirmasi) {
      _showMessage(
        'Konfirmasi password tidak cocok.',
        Colors.red,
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();

    // ==========================================
    // AMBIL DAFTAR AKUN
    // ==========================================

    List<Map<String, dynamic>> daftarAkun = [];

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
    // MIGRASI AKUN LAMA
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
    // CEK USERNAME SUDAH ADA
    // ==========================================

    final usernameSudahAda = daftarAkun.any(
      (akun) =>
          akun['username']
              .toString()
              .toLowerCase() ==
          username.toLowerCase(),
    );

    if (usernameSudahAda) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      _showMessage(
        'Username sudah digunakan.',
        Colors.red,
      );

      return;
    }

    // ==========================================
    // TAMBAH AKUN BARU
    // ==========================================

    daftarAkun.add({
      'email': email,
      'username': username,
      'password': password,
    });

    // ==========================================
    // SIMPAN SEMUA AKUN
    // ==========================================

    await prefs.setString(
      'daftarAkun',
      jsonEncode(daftarAkun),
    );

    await prefs.setBool(
      'akunSudahDibuat',
      true,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    _showMessage(
      'Akun FIMALE berhasil dibuat.',
      Colors.green,
    );

    await Future.delayed(
      const Duration(milliseconds: 800),
    );

    if (!mounted) return;

    Navigator.pop(context);
  }

  void _showMessage(
    String message,
    Color color,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Buat Akun',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            children: [
              const SizedBox(height: 20),

              // ICON
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: primaryBlue.withOpacity(0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: primaryBlue,
                  size: 42,
                ),
              ),

              const SizedBox(height: 18),

              // JUDUL
              const Text(
                'Buat Akun FIMALE',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Buat akun untuk mulai menggunakan FIMALE.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 28),

              // EMAIL
              TextField(
                controller: emailController,
                keyboardType:
                    TextInputType.emailAddress,
                decoration: _inputDecoration(
                  label: 'Email',
                  icon: Icons.email_outlined,
                ),
              ),

              const SizedBox(height: 16),

              // USERNAME
              TextField(
                controller: usernameController,
                decoration: _inputDecoration(
                  label: 'Username',
                  icon: Icons.person_outline,
                ),
              ),

              const SizedBox(height: 16),

              // PASSWORD
              TextField(
                controller: passwordController,
                obscureText: !passwordVisible,
                decoration: _inputDecoration(
                  label: 'Password',
                  icon: Icons.lock_outline,
                ).copyWith(
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        passwordVisible =
                            !passwordVisible;
                      });
                    },
                    icon: Icon(
                      passwordVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // KONFIRMASI PASSWORD
              TextField(
                controller: konfirmasiController,
                obscureText: !konfirmasiVisible,
                decoration: _inputDecoration(
                  label: 'Konfirmasi Password',
                  icon: Icons.lock_reset_outlined,
                ).copyWith(
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        konfirmasiVisible =
                            !konfirmasiVisible;
                      });
                    },
                    icon: Icon(
                      konfirmasiVisible
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // TOMBOL BUAT AKUN
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed:
                      isLoading ? null : buatAkun,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(14),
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
                          'Buat Akun',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}