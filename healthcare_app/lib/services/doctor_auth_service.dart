import 'dart:convert';

import 'package:http/http.dart' as http;

import 'doctor_token_storage.dart';

class DoctorAuthService {
  static const String baseUrl = 'http://10.103.82.143:5048';

  static Future<Map<String, dynamic>> loginDoctor({
    required int staffId,
    required String registrationNo,
  }) async {
    final url = Uri.parse('$baseUrl/api/DoctorAuth/login');

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'staffID': staffId,
            'professionalRegistrationNo': registrationNo,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      await DoctorTokenStorage.saveToken(data['accessToken']);

      return data;
    }

    throw Exception(data['message'] ?? 'Doctor login failed.');
  }
}
