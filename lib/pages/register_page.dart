
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  final _loading = false.obs;
  final _passwordVisible = false.obs;

  final AuthController _auth = Get.find<AuthController>();

  static const Color brown = Color(0xFF68452C);
  static const Color cream = Color(0xFFFAF7F0);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();

    _loading.close();
    _passwordVisible.close();

    super.dispose();
  }

  // Menampilkan notifikasi.
  void _showMessage({
    required String title,
    required String message,
    required bool success,
  }) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: success
          ? const Color(0xFFE8F0E5)
          : const Color(0xFFFFE5E5),
      colorText: success ? brown : Colors.red.shade900,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 4),
      icon: Icon(
        success ? Icons.check_circle : Icons.error_outline,
        color: success ? Colors.green : Colors.red,
      ),
    );
  }

  // Proses registrasi.
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _loading.value = true;

    try {
      final error = await _auth.register(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (error != null) {
        _showMessage(
          title: 'Registrasi gagal',
          message: error,
          success: false,
        );
      } else {
        _showMessage(
          title: 'Registrasi berhasil!',
          message:
          'Akun RasaNusa berhasil dibuat. Selamat datang, ${_nameController.text.trim()}!',
          success: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        title: 'Terjadi kesalahan',
        message: 'Registrasi gagal. Silakan coba kembali.',
        success: false,
      );
    } finally {
      if (mounted) {
        _loading.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,

      appBar: AppBar(
        backgroundColor: cream,
        foregroundColor: brown,
        elevation: 0,
        title: const Text('Buat Akun'),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Daftar RasaNusa',
                  style: TextStyle(
                    color: brown,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Lengkapi data berikut untuk membuat akun baru.',
                  style: TextStyle(
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 28),

                // Nama lengkap.
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: _decoration(
                    'Nama lengkap',
                    Icons.person_outline,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama wajib diisi.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Email.
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _decoration(
                    'Email',
                    Icons.email_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email wajib diisi.';
                    }

                    if (!GetUtils.isEmail(value.trim())) {
                      return 'Format email tidak valid.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Password.
                Obx(
                      () => TextFormField(
                    controller: _passwordController,
                    obscureText: !_passwordVisible.value,
                    decoration: _decoration(
                      'Password (minimal 6 karakter)',
                      Icons.lock_outline,
                    ).copyWith(
                      suffixIcon: IconButton(
                        onPressed: () {
                          _passwordVisible.toggle();
                        },
                        icon: Icon(
                          _passwordVisible.value
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'Password minimal 6 karakter.';
                      }

                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Konfirmasi password.
                TextFormField(
                  controller: _confirmController,
                  obscureText: true,
                  decoration: _decoration(
                    'Konfirmasi password',
                    Icons.lock_reset_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Konfirmasi password wajib diisi.';
                    }

                    if (value != _passwordController.text) {
                      return 'Konfirmasi password tidak sama.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Tombol daftar.
                Obx(
                      () => ElevatedButton(
                    onPressed: _loading.value ? null : _register,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: brown,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: brown.withOpacity(0.6),
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: _loading.value
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Text(
                      'Daftar',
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
      ),
    );
  }

  // Dekorasi input.
  InputDecoration _decoration(
      String label,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,

      prefixIcon: Icon(
        icon,
        color: brown,
      ),

      filled: true,
      fillColor: Colors.white,

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE4D9CB),
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: brown,
          width: 1.5,
        ),
      ),
    );
  }
}