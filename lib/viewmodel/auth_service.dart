
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _usersKey = 'pokedex_users';
  static const String _loginKey = 'is_logged_in';
  static const String _currentEmailKey = 'current_user_email';

  // Mengambil seluruh akun yang sudah terdaftar
  static Future<List<Map<String, dynamic>>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_usersKey);

    if (data == null) return [];

    final List<dynamic> decoded = jsonDecode(data);

    return decoded
        .map((user) => Map<String, dynamic>.from(user))
        .toList();
  }

  // Registrasi akun baru
  static Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getUsers();

    final normalizedEmail = email.trim().toLowerCase();

    final existingUser = users.any(
          (user) => user['email'] == normalizedEmail,
    );

    if (existingUser) {
      throw Exception('Email sudah terdaftar');
    }

    users.add({
      'name': name.trim(),
      'email': normalizedEmail,
      'password': password,
    });

    await prefs.setString(_usersKey, jsonEncode(users));
  }

  // Login dengan email dan password
  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getUsers();

    final normalizedEmail = email.trim().toLowerCase();

    final user = users.where(
          (user) => user['email'] == normalizedEmail &&
          user['password'] == password,
    );

    if (user.isEmpty) {
      throw Exception('Email atau password salah');
    }

    await prefs.setBool(_loginKey, true);
    await prefs.setString(_currentEmailKey, normalizedEmail);
  }

  // Memeriksa status login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loginKey) ?? false;
  }

  // Mengambil profil pengguna yang sedang login
  static Future<Map<String, String>> getProfile() async {
    final prefs = await SharedPreferences.getInstance();

    final currentEmail = prefs.getString(_currentEmailKey);

    final users = await _getUsers();

    final user = users.where(
          (user) => user['email'] == currentEmail,
    );

    if (user.isEmpty) {
      return {
        'name': 'Pengguna',
        'email': '',
      };
    }

    return {
      'name': user.first['name'] ?? 'Pengguna',
      'email': user.first['email'] ?? '',
    };
  }

  // Logout tanpa menghapus akun terdaftar
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_loginKey);
    await prefs.remove(_currentEmailKey);
  }
}
