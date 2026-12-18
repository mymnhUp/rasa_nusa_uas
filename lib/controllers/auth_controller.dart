
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  // Key penyimpanan akun dan sesi.
  static const String _usersKey = 'rasa_nusa_users';
  static const String _sessionKey = 'rasa_nusa_session';

  // Status autentikasi.
  final RxBool isLoggedIn = false.obs;
  final RxString userName = ''.obs;
  final RxString userEmail = ''.obs;

  late SharedPreferences _preferences;

  bool _isInitialized = false;

  // =====================================================
  // INISIALISASI
  // =====================================================

  Future<void> initialize() async {
    await _ensureInitialized();

    // Perbarui data dari penyimpanan.
    await _preferences.reload();

    final email = _preferences.getString(_sessionKey);

    if (email == null || email.isEmpty) {
      isLoggedIn.value = false;
      userName.value = '';
      userEmail.value = '';
      return;
    }

    final users = _readUsers();
    final user = users[email.toLowerCase()];

    if (user == null) {
      await _preferences.remove(_sessionKey);
      isLoggedIn.value = false;
      return;
    }

    userEmail.value = email;
    userName.value = (user['name'] ?? '').toString();
    isLoggedIn.value = true;
  }

  // Memastikan SharedPreferences sudah siap.
  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;

    _preferences = await SharedPreferences.getInstance();
    _isInitialized = true;
  }

  // =====================================================
  // MEMBACA DATA PENGGUNA
  // =====================================================

  Map<String, dynamic> _readUsers() {
    final raw = _preferences.getString(_usersKey);

    if (raw == null || raw.isEmpty) {
      return {};
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is! Map) {
        return {};
      }

      return Map<String, dynamic>.from(decoded);
    } catch (e) {
      return {};
    }
  }

  // =====================================================
  // HASH PASSWORD
  // =====================================================

  String _hashPassword(String salt, String password) {
    return sha256
        .convert(utf8.encode('$salt:$password'))
        .toString();
  }

  // Membuat salt acak.
  String _createSalt() {
    final random = Random.secure();

    final values = List<int>.generate(
      16,
          (_) => random.nextInt(256),
    );

    return base64UrlEncode(values);
  }

  // =====================================================
  // REGISTRASI
  // =====================================================

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _ensureInitialized();
    await _preferences.reload();

    final normalizedEmail = email.trim().toLowerCase();
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      return 'Nama wajib diisi.';
    }

    if (normalizedEmail.isEmpty) {
      return 'Email wajib diisi.';
    }

    if (password.length < 6) {
      return 'Password minimal 6 karakter.';
    }

    try {
      // Ambil data akun terbaru.
      final users = _readUsers();

      // Periksa email yang sudah terdaftar.
      if (users.containsKey(normalizedEmail)) {
        return 'Email sudah terdaftar. Gunakan email lain.';
      }

      // Buat salt dan hash password.
      final salt = _createSalt();

      users[normalizedEmail] = {
        'name': normalizedName,
        'salt': salt,
        'passwordHash': _hashPassword(salt, password),
      };

      // Simpan seluruh data pengguna.
      final saved = await _preferences.setString(
        _usersKey,
        jsonEncode(users),
      );

      if (!saved) {
        return 'Akun gagal disimpan. Silakan coba kembali.';
      }

      // Periksa kembali data yang tersimpan.
      await _preferences.reload();

      final savedUsers = _readUsers();

      if (!savedUsers.containsKey(normalizedEmail)) {
        return 'Data akun tidak ditemukan setelah disimpan.';
      }

      // Buat sesi login setelah akun berhasil disimpan.
      final sessionStarted = await _startSession(
        normalizedEmail,
        normalizedName,
      );

      if (!sessionStarted) {
        return 'Akun berhasil dibuat, tetapi sesi login gagal disimpan.';
      }

      return null;
    } catch (e) {
      return 'Terjadi kesalahan saat menyimpan akun.';
    }
  }

  // =====================================================
  // LOGIN
  // =====================================================

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    await _ensureInitialized();

    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail.isEmpty) {
      return 'Email wajib diisi.';
    }

    if (password.isEmpty) {
      return 'Password wajib diisi.';
    }

    try {
      // Ambil data terbaru dari penyimpanan.
      await _preferences.reload();

      final users = _readUsers();

      // Cari akun berdasarkan email.
      final user = users[normalizedEmail];

      if (user == null) {
        return 'Email belum terdaftar.';
      }

      // Pastikan data akun memiliki format yang benar.
      if (user is! Map) {
        return 'Data akun tidak valid. Silakan hubungi pengelola aplikasi.';
      }

      final salt = (user['salt'] ?? '').toString();
      final savedHash = (user['passwordHash'] ?? '').toString();

      if (salt.isEmpty || savedHash.isEmpty) {
        return 'Data autentikasi akun tidak lengkap.';
      }

      // Periksa password.
      final enteredHash = _hashPassword(salt, password);

      if (enteredHash != savedHash) {
        return 'Password yang kamu masukkan salah.';
      }

      // Buat sesi login.
      final sessionStarted = await _startSession(
        normalizedEmail,
        (user['name'] ?? '').toString(),
      );

      if (!sessionStarted) {
        return 'Gagal menyimpan sesi login.';
      }

      return null;
    } catch (e) {
      return 'Terjadi kesalahan saat login.';
    }
  }

  // =====================================================
  // MEMBUAT SESI LOGIN
  // =====================================================

  Future<bool> _startSession(
      String email,
      String name,
      ) async {
    await _ensureInitialized();

    final saved = await _preferences.setString(
      _sessionKey,
      email,
    );

    if (!saved) {
      return false;
    }

    // Pastikan sesi benar-benar tersimpan.
    await _preferences.reload();

    final savedEmail = _preferences.getString(_sessionKey);

    if (savedEmail != email) {
      return false;
    }

    userEmail.value = email;
    userName.value = name;
    isLoggedIn.value = true;

    return true;
  }

  // =====================================================
  // LOGOUT
  // =====================================================

  Future<void> logout() async {
    await _ensureInitialized();

    // Hanya menghapus sesi, bukan data akun.
    await _preferences.remove(_sessionKey);

    isLoggedIn.value = false;
    userName.value = '';
    userEmail.value = '';
  }
}