import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // SAVE JWT TOKEN
  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'patient_access_token', value: token);
  }

  // RETRIEVE JWT TOKEN
  static Future<String?> getToken() async {
    return await _storage.read(key: 'patient_access_token');
  }

  // DELETE JWT TOKEN DURING LOGOUT
  static Future<void> deleteToken() async {
    await _storage.delete(key: 'patient_access_token');
  }
}
