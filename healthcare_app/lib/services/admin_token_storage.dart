import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AdminTokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'admin_access_token', value: token);
  }

  static Future<String?> getToken() async {
    return _storage.read(key: 'admin_access_token');
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'admin_access_token');
  }
}
