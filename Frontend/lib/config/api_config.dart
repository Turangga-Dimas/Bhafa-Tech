import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  // Default URL:
  // - 10.0.2.2 untuk Android Emulator
  // - localhost untuk Browser / Windows
  // - Ganti dengan IP WiFi Laptop (misal: 192.168.1.10) jika dites di HP fisik
  static const String defaultHost = '10.0.2.2:5000';

  static String get baseUrl => 'http://$currentHost/api/v1';
  static String get uploadsUrl => 'http://$currentHost/uploads/products';

  static String currentHost = defaultHost;

  static Future<void> loadHost() async {
    final prefs = await SharedPreferences.getInstance();
    currentHost = prefs.getString('custom_host') ?? defaultHost;
  }

  static Future<void> setHost(String host) async {
    final prefs = await SharedPreferences.getInstance();
    currentHost = host;
    await prefs.setString('custom_host', host);
  }
}
