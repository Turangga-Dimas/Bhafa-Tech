import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  // Otomatis sesuaikan host default berdasarkan platform:
  // - Web / Windows / Desktop: 127.0.0.1:5000
  // - Android Emulator: 10.0.2.2:5000
  // - HP Fisik / Vercel: bisa diubah lewat ikon Pengaturan (⚙️)
  static String get defaultHost {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return '127.0.0.1:5000';
    }
    return '10.0.2.2:5000';
  }

  static String currentHost = defaultHost;

  static String get _origin {
    final trimmed = currentHost.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'http://$trimmed';
  }

  static String get baseUrl => '$_origin/api/v1';
  static String get uploadsUrl => '$_origin/uploads/products';

  static Future<void> loadHost() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('custom_host');
    if (saved != null && saved.trim().isNotEmpty) {
      currentHost = saved.trim();
    } else {
      currentHost = defaultHost;
    }
  }

  static Future<void> setHost(String host) async {
    final prefs = await SharedPreferences.getInstance();
    final cleaned = host.trim();
    if (cleaned.isEmpty) {
      currentHost = defaultHost;
      await prefs.remove('custom_host');
    } else {
      currentHost = cleaned;
      await prefs.setString('custom_host', cleaned);
    }
  }
}
