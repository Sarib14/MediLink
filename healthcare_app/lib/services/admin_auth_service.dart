import 'dart:convert';

import 'package:http/http.dart' as http;

import 'admin_token_storage.dart';

class AdminAuthService {
  static const String baseUrl = 'http://10.103.82.143:5048';

  static Future<Map<String, dynamic>> login({
    required int staffId,
    required String registrationNo,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/api/AdminAuth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'staffID': staffId,
            'professionalRegistrationNo': registrationNo,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      await AdminTokenStorage.saveToken(data['accessToken'].toString());
      return data;
    }

    throw Exception(data['message'] ?? 'Administrator login failed.');
  }

  static Future<List<dynamic>> fetchHospitals() async {
    return _fetchProtectedList('/api/AdminManagement/hospitals');
  }

  static Future<List<dynamic>> fetchStaff() async {
    return _fetchProtectedList('/api/AdminManagement/staff');
  }

  static Future<List<dynamic>> fetchAccreditation() async {
    return _fetchProtectedList('/api/AdminManagement/accreditation');
  }

  static Future<List<dynamic>> fetchAppointments() async {
    return _fetchProtectedList('/api/AdminManagement/appointments');
  }

  static Future<Map<String, dynamic>> fetchReportSummary() async {
    return _fetchProtectedObject('/api/AdminManagement/reports/summary');
  }

  static Future<List<dynamic>> fetchPatients({String? search}) async {
    final suffix = search == null || search.trim().isEmpty
        ? ''
        : '?search=${Uri.encodeQueryComponent(search.trim())}';
    return _fetchProtectedList('/api/AdminManagement/patients$suffix');
  }

  static Future<void> createPatient(Map<String, dynamic> request) async {
    await _sendProtectedJson(
      '/api/AdminManagement/patients',
      httpMethod: 'POST',
      body: request,
    );
  }

  static Future<void> updatePatient(
    int patientId,
    Map<String, dynamic> request,
  ) async {
    await _sendProtectedJson(
      '/api/AdminManagement/patients/$patientId',
      httpMethod: 'PUT',
      body: request,
    );
  }

  static Future<void> createHospital(Map<String, dynamic> request) async {
    await _sendProtectedJson(
      '/api/AdminManagement/hospitals',
      httpMethod: 'POST',
      body: request,
    );
  }

  static Future<void> updateHospital(
    int hospitalId,
    Map<String, dynamic> request,
  ) async {
    await _sendProtectedJson(
      '/api/AdminManagement/hospitals/$hospitalId',
      httpMethod: 'PUT',
      body: request,
    );
  }

  static Future<void> deleteHospital(int hospitalId) async {
    await _sendProtectedJson(
      '/api/AdminManagement/hospitals/$hospitalId',
      httpMethod: 'DELETE',
    );
  }

  static Future<void> createStaff(Map<String, dynamic> request) async {
    await _sendProtectedJson(
      '/api/AdminManagement/staff',
      httpMethod: 'POST',
      body: request,
    );
  }

  static Future<void> updateStaff(
    int staffId,
    Map<String, dynamic> request,
  ) async {
    await _sendProtectedJson(
      '/api/AdminManagement/staff/$staffId',
      httpMethod: 'PUT',
      body: request,
    );
  }

  static Future<void> deactivateStaff(int staffId) async {
    await _sendProtectedJson(
      '/api/AdminManagement/staff/$staffId',
      httpMethod: 'DELETE',
    );
  }

  static Future<void> _sendProtectedJson(
    String path, {
    required String httpMethod,
    Map<String, dynamic>? body,
  }) async {
    final token = await AdminTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Administrator authentication token not found.');
    }

    final uri = Uri.parse('$baseUrl$path');
    final headers = {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    final request = httpMethod == 'POST'
        ? http.post(uri, headers: headers, body: jsonEncode(body ?? {}))
        : httpMethod == 'PUT'
        ? http.put(uri, headers: headers, body: jsonEncode(body ?? {}))
        : http.delete(uri, headers: headers);
    final response = await request.timeout(const Duration(seconds: 15));

    if (response.statusCode == 200 ||
        response.statusCode == 201 ||
        response.statusCode == 204) {
      return;
    }

    if (response.statusCode == 401) {
      await AdminTokenStorage.deleteToken();
      throw Exception('Administrator session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Administration operation failed. Status: ${response.statusCode}',
    );
  }

  static Future<List<dynamic>> _fetchProtectedList(String path) async {
    final token = await AdminTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Administrator authentication token not found.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl$path'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    if (response.statusCode == 401) {
      await AdminTokenStorage.deleteToken();
      throw Exception('Administrator session has expired.');
    }

    throw Exception(
      'Unable to load administration data. '
      'Status: ${response.statusCode}',
    );
  }

  static Future<Map<String, dynamic>> _fetchProtectedObject(String path) async {
    final token = await AdminTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Administrator authentication token not found.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl$path'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    if (response.statusCode == 401) {
      await AdminTokenStorage.deleteToken();
      throw Exception('Administrator session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to load administration report. '
              'Status: ${response.statusCode}',
    );
  }
}
