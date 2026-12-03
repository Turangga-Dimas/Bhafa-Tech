import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';

class AuthService {
  static const String tokenKey = 'jwt_token';
  static const String userKey = 'user_data';
  static String get _connectionFailureMessage =>
      'Tidak dapat terhubung ke server di ${ApiConfig.currentHost}. '
      'Jika menggunakan HP Android fisik, buka Pengaturan Server dan isi '
      'IPv4 komputer:5000 (cek dengan perintah ipconfig), bukan 10.0.2.2. '
      'Pastikan HP dan komputer berada di Wi-Fi yang sama.';

  // 1. Simpan Token & User ke SharedPreferences
  static Future<void> saveAuthData(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
    await prefs.setString(userKey, jsonEncode(user.toJson()));
  }

  // 2. Ambil Token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  // 3. Ambil User Tersimpan
  static Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString(userKey);
    if (userStr != null) {
      try {
        return UserModel.fromJson(jsonDecode(userStr));
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  // 4. Cek apakah sudah login
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // 5. Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userKey);
  }

  static Future<Map<String, dynamic>> setStoreOpen(bool isOpen) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'success': false, 'message': 'Sesi login tidak ditemukan.'};
      }

      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/auth/store-status'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({'is_store_open': isOpen}),
          )
          .timeout(const Duration(seconds: 12));
      final data = jsonDecode(response.body);
      return {
        'success': response.statusCode == 200 && data['success'] == true,
        'message': data['message'] ?? 'Gagal mengubah status toko.',
        'is_store_open': data['data']?['is_store_open'],
      };
    } on TimeoutException {
      return {'success': false, 'message': _connectionFailureMessage};
    } catch (error) {
      return {
        'success': false,
        'message': 'Gagal mengubah status toko: $error',
      };
    }
  }

  // 6. API Login
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 12));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final token = data['token'];
        final user = UserModel.fromJson(data['user']);
        await saveAuthData(token, user);
        return {'success': true, 'message': data['message'], 'user': user};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login gagal'};
      }
    } on TimeoutException {
      return {'success': false, 'message': _connectionFailureMessage};
    } catch (e) {
      return {
        'success': false,
        'message': '$_connectionFailureMessage Detail: $e',
      };
    }
  }

  // 7. API Register
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
    String role = 'customer',
    String? storeName,
    String? storeDescription,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
              'phone': phone,
              'address': address,
              'role': role,
              'store_name': storeName,
              'store_description': storeDescription,
            }),
          )
          .timeout(const Duration(seconds: 12));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Registrasi gagal'};
      }
    } on TimeoutException {
      return {'success': false, 'message': _connectionFailureMessage};
    } catch (e) {
      return {
        'success': false,
        'message': '$_connectionFailureMessage Detail: $e',
      };
    }
  }

  // 8. Ambil Profil Terbaru dari Backend
  static Future<UserModel?> fetchProfile() async {
    final token = await getToken();
    if (token == null) return null;

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final user = UserModel.fromJson(data['data']);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(userKey, jsonEncode(user.toJson()));
          return user;
        }
      }
    } catch (_) {}
    return getCurrentUser();
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String phone,
    required String address,
    String? storeName,
    String? storeDescription,
  }) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'success': false, 'message': 'Sesi login tidak ditemukan.'};
      }

      final payload = <String, dynamic>{
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
      };
      if (storeName != null) payload['store_name'] = storeName.trim();
      if (storeDescription != null) {
        payload['store_description'] = storeDescription.trim();
      }

      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/auth/profile'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 12));
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final user = UserModel.fromJson(data['data']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(userKey, jsonEncode(user.toJson()));
        return {
          'success': true,
          'message': data['message'] ?? 'Profil berhasil diperbarui.',
          'user': user,
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Profil gagal diperbarui.',
      };
    } on TimeoutException {
      return {'success': false, 'message': _connectionFailureMessage};
    } catch (error) {
      return {
        'success': false,
        'message': 'Gagal memperbarui profil: $error',
      };
    }
  }
}
