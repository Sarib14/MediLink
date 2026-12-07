import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DoctorTokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'doctor_access_token', value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: 'doctor_access_token');
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'doctor_access_token');
  }
}
