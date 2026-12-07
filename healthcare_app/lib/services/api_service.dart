import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/hospital.dart';
import '../models/patient_profile.dart';
import '../models/medical_record.dart';
import '../models/prescription.dart';
import '../models/lab_result.dart';
import '../models/appointment.dart';
import '../models/doctor_appointment.dart';
import '../models/doctor_patient_record.dart';
import '../models/doctor_prescription.dart';

import 'token_storage.dart';
import 'doctor_token_storage.dart';

class ApiService {
  static const String baseUrl = 'http://10.103.82.143:5048';

  // FETCH HOSPITALS
  static Future<List<Hospital>> fetchHospitals() async {
    final url = Uri.parse('$baseUrl/api/Hospitals');

    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return Hospital.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    throw Exception('Failed to load hospitals. Status: ${response.statusCode}');
  }

  // REQUEST PATIENT OTP
  static Future<Map<String, dynamic>> requestPatientOtp({
    required String mrn,
    required String contact,
  }) async {
    final url = Uri.parse('$baseUrl/api/PatientAuth/request-otp');

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'mrn': mrn, 'contact': contact}),
        )
        .timeout(const Duration(seconds: 15));

    final Map<String, dynamic> data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(data['message'] ?? 'Unable to request OTP.');
  }

  // VERIFY PATIENT OTP
  static Future<Map<String, dynamic>> verifyPatientOtp({
    required String mrn,
    required String contact,
    required String otp,
  }) async {
    final url = Uri.parse('$baseUrl/api/PatientAuth/verify-otp');

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'mrn': mrn, 'contact': contact, 'otp': otp}),
        )
        .timeout(const Duration(seconds: 15));

    final Map<String, dynamic> data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    }

    throw Exception(data['message'] ?? 'OTP verification failed.');
  }

  // FETCH AUTHENTICATED PATIENT PROFILE
  static Future<PatientProfile> fetchMyProfile() async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in again.');
    }

    final url = Uri.parse('$baseUrl/api/PatientProfile/me');

    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return PatientProfile.fromJson(data as Map<String, dynamic>);
    }

    if (response.statusCode == 401) {
      await TokenStorage.deleteToken();

      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(
      'Unable to retrieve patient profile. '
      'Status: ${response.statusCode}',
    );
  }

  // FETCH AUTHENTICATED PATIENT MEDICAL RECORDS
  static Future<List<MedicalRecord>> fetchMyMedicalRecords() async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in again.');
    }

    final url = Uri.parse('$baseUrl/api/PatientMedicalRecords/me');

    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return MedicalRecord.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    if (response.statusCode == 401) {
      await TokenStorage.deleteToken();

      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(
      'Unable to retrieve medical records. '
      'Status: ${response.statusCode}',
    );
  }

  // FETCH AUTHENTICATED PATIENT PRESCRIPTIONS
  static Future<List<Prescription>> fetchMyPrescriptions() async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in again.');
    }

    final url = Uri.parse('$baseUrl/api/PatientPrescriptions/me');

    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return Prescription.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    if (response.statusCode == 401) {
      await TokenStorage.deleteToken();

      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(
      'Unable to retrieve prescriptions. '
      'Status: ${response.statusCode}',
    );
  }

  // FETCH AUTHENTICATED PATIENT LAB RESULTS
  static Future<List<LabResult>> fetchMyLabResults() async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in again.');
    }

    final url = Uri.parse('$baseUrl/api/PatientLabResults/me');

    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return LabResult.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    if (response.statusCode == 401) {
      await TokenStorage.deleteToken();

      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(
      'Unable to retrieve lab results. '
      'Status: ${response.statusCode}',
    );
  }

  // FETCH AUTHENTICATED PATIENT APPOINTMENTS
  static Future<List<Appointment>> fetchMyAppointments() async {
    final token = await TokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in again.');
    }

    final url = Uri.parse('$baseUrl/api/PatientAppointments/me');

    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return Appointment.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    if (response.statusCode == 401) {
      await TokenStorage.deleteToken();

      throw Exception('Your session has expired. Please log in again.');
    }

    throw Exception(
      'Unable to retrieve appointments. '
      'Status: ${response.statusCode}',
    );
  }

  static Future<void> cancelMyAppointment(int appointmentId) async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/api/PatientAppointments/$appointmentId/cancel'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await TokenStorage.deleteToken();
      throw Exception('Your session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to cancel appointment. Status: ${response.statusCode}',
    );
  }

  static Future<void> bookMyAppointment({
    required int hospitalId,
    required int doctorStaffId,
    required DateTime appointmentDateTime,
  }) async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }

    final response = await http
        .post(
          Uri.parse('$baseUrl/api/PatientAppointments/book'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'hospitalId': hospitalId,
            'doctorStaffId': doctorStaffId,
            'appointmentDateTime': appointmentDateTime
                .toUtc()
                .toIso8601String(),
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await TokenStorage.deleteToken();
      throw Exception('Your session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to book appointment. Status: ${response.statusCode}',
    );
  }

  static Future<List<dynamic>> fetchDoctorsByHospital(int hospitalId) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/api/PatientAppointments/doctors/$hospitalId'),
          headers: {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception(
      'Unable to retrieve doctors. Status: ${response.statusCode}',
    );
  }

  static Future<List<dynamic>> fetchMyReferrals() async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl/api/PatientReferrals/me'),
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
      await TokenStorage.deleteToken();
      throw Exception('Your session has expired.');
    }

    throw Exception(
      'Unable to retrieve referrals. Status: ${response.statusCode}',
    );
  }

  // FETCH DOCTOR APPOINTMENTS
  static Future<List<DoctorAppointment>> fetchDoctorAppointments() async {
    final token = await DoctorTokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Doctor authentication token not found. Please log in again.',
      );
    }

    final url = Uri.parse('$baseUrl/api/DoctorAppointments/my-appointments');

    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return DoctorAppointment.fromJson(item as Map<String, dynamic>);
      }).toList();
    }

    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();

      throw Exception('Doctor session has expired. Please log in again.');
    }

    throw Exception(
      'Unable to retrieve doctor appointments. '
      'Status: ${response.statusCode}',
    );
  }

  // UPDATE AN APPOINTMENT ASSIGNED TO THE LOGGED-IN DOCTOR
  static Future<void> updateDoctorAppointmentStatus({
    required int appointmentId,
    required String status,
  }) async {
    final token = await DoctorTokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Doctor authentication token not found. Please log in again.',
      );
    }

    final url = Uri.parse(
      '$baseUrl/api/DoctorAppointments/$appointmentId/status',
    );

    final response = await http
        .put(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'status': status}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired. Please log in again.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;

    throw Exception(
      data['message'] ??
          'Unable to update appointment. Status: ${response.statusCode}',
    );
  }

  // FETCH AUTHORIZED PATIENT RECORDS FOR THE LOGGED-IN DOCTOR
  static Future<DoctorPatientRecord> fetchDoctorPatientRecords(
    int patientId,
  ) async {
    final token = await DoctorTokenStorage.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Doctor authentication token not found. Please log in again.',
      );
    }

    final url = Uri.parse('$baseUrl/api/DoctorPatientRecords/$patientId');

    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return DoctorPatientRecord.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();

      throw Exception('Doctor session has expired. Please log in again.');
    }

    if (response.statusCode == 403) {
      throw Exception('You are not authorized to view this patient’s records.');
    }

    throw Exception(
      'Unable to retrieve patient records. '
      'Status: ${response.statusCode}',
    );
  }

  static Future<List<DoctorMedicine>> fetchDoctorMedicines() async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception(
        'Doctor authentication token not found. Please log in again.',
      );
    }

    final url = Uri.parse('$baseUrl/api/DoctorPrescriptions/medicines');
    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data
          .map((item) => DoctorMedicine.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired. Please log in again.');
    }

    throw Exception(
      'Unable to retrieve medicines. Status: ${response.statusCode}',
    );
  }

  static Future<List<DoctorPrescription>> fetchDoctorPrescriptions(
    int patientId,
  ) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception(
        'Doctor authentication token not found. Please log in again.',
      );
    }

    final url = Uri.parse(
      '$baseUrl/api/DoctorPrescriptions/patient/$patientId',
    );
    final response = await http
        .get(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data
          .map(
            (item) => DoctorPrescription.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired. Please log in again.');
    }

    if (response.statusCode == 403) {
      throw Exception(
        'You are not authorized to view this patient’s prescriptions.',
      );
    }

    throw Exception(
      'Unable to retrieve prescriptions. Status: ${response.statusCode}',
    );
  }

  static Future<void> createDoctorPrescription({
    required int encounterId,
    required List<Map<String, dynamic>> items,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception(
        'Doctor authentication token not found. Please log in again.',
      );
    }

    final url = Uri.parse('$baseUrl/api/DoctorPrescriptions');
    final response = await http
        .post(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'encounterId': encounterId, 'items': items}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return;
    }

    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired. Please log in again.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to create prescription. Status: ${response.statusCode}',
    );
  }

  static Future<void> updateDoctorPrescriptionStatus({
    required int prescriptionId,
    required String status,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/api/DoctorPrescriptions/$prescriptionId/status'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'status': status}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to update prescription. Status: ${response.statusCode}',
    );
  }

  static Future<void> updateDoctorPrescriptionItem({
    required int prescriptionItemId,
    String? medicineId,
    String? dose,
    String? route,
    String? frequency,
    String? duration,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .put(
          Uri.parse(
            '$baseUrl/api/DoctorPrescriptions/items/$prescriptionItemId',
          ),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'medicineId': medicineId,
            'dose': dose,
            'route': route,
            'frequency': frequency,
            'duration': duration,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to update prescription item. Status: ${response.statusCode}',
    );
  }

  static Future<void> deleteDoctorPrescriptionItem(
    int prescriptionItemId,
  ) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .delete(
          Uri.parse(
            '$baseUrl/api/DoctorPrescriptions/items/$prescriptionItemId',
          ),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to delete prescription item. Status: ${response.statusCode}',
    );
  }

  static Future<List<dynamic>> fetchDoctorLabTests() async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl/api/DoctorLabOrders/tests'),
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
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    throw Exception(
      'Unable to retrieve lab tests. Status: ${response.statusCode}',
    );
  }

  static Future<List<dynamic>> fetchDoctorLabOrders(int patientId) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl/api/DoctorLabOrders/patient/$patientId'),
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
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    if (response.statusCode == 403) {
      throw Exception(
        'You are not authorized to view this patient’s lab orders.',
      );
    }

    throw Exception(
      'Unable to retrieve lab orders. Status: ${response.statusCode}',
    );
  }

  static Future<void> createDoctorLabOrder({
    required int encounterId,
    required int testId,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .post(
          Uri.parse('$baseUrl/api/DoctorLabOrders'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'encounterId': encounterId, 'testId': testId}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;

    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to create lab order. Status: ${response.statusCode}',
    );
  }

  static Future<void> updateDoctorLabOrderStatus({
    required int labOrderId,
    required String status,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/api/DoctorLabOrders/$labOrderId/status'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'status': status}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to update lab order. Status: ${response.statusCode}',
    );
  }

  static Future<void> createDoctorLabResult({
    required int labOrderId,
    required String resultValue,
    String? units,
    String? referenceRange,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .post(
          Uri.parse('$baseUrl/api/DoctorLabOrders/$labOrderId/results'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'resultValue': resultValue,
            'units': units,
            'referenceRange': referenceRange,
            'resultStatus': 'Final',
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to enter lab result. Status: ${response.statusCode}',
    );
  }

  static Future<void> updateDoctorLabResult({
    required int resultId,
    required String resultValue,
    String? units,
    String? referenceRange,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/api/DoctorLabOrders/results/$resultId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'resultValue': resultValue,
            'units': units,
            'referenceRange': referenceRange,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to update lab result. Status: ${response.statusCode}',
    );
  }

  static Future<void> deleteDoctorLabResult(int resultId) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .delete(
          Uri.parse('$baseUrl/api/DoctorLabOrders/results/$resultId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to delete lab result. Status: ${response.statusCode}',
    );
  }

  static Future<List<dynamic>> fetchDoctorReferralHospitals() async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl/api/DoctorReferrals/hospitals'),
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
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    throw Exception(
      'Unable to retrieve hospitals. Status: ${response.statusCode}',
    );
  }

  static Future<List<dynamic>> fetchDoctorPatientReferrals(
    int patientId,
  ) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl/api/DoctorReferrals/patient/$patientId'),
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
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    if (response.statusCode == 403) {
      throw Exception(
        'You are not authorized to view this patient’s referrals.',
      );
    }

    throw Exception(
      'Unable to retrieve referrals. Status: ${response.statusCode}',
    );
  }

  static Future<void> createDoctorReferral({
    required int encounterId,
    required int hospitalId,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .post(
          Uri.parse('$baseUrl/api/DoctorReferrals'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'encounterId': encounterId,
            'toHospitalId': hospitalId,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;

    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to create referral. Status: ${response.statusCode}',
    );
  }

  static Future<void> updateDoctorReferralStatus({
    required int referralId,
    required String status,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/api/DoctorReferrals/$referralId/status'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'status': status}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to update referral. Status: ${response.statusCode}',
    );
  }

  static Future<void> updateDoctorReferral({
    required int referralId,
    required int hospitalId,
    required DateTime referralDate,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/api/DoctorReferrals/$referralId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'toHospitalId': hospitalId,
            'referralDate': referralDate.toIso8601String().split('T').first,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to edit referral. Status: ${response.statusCode}',
    );
  }

  static Future<void> cancelDoctorReferral(int referralId) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .delete(
          Uri.parse('$baseUrl/api/DoctorReferrals/$referralId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to cancel referral. Status: ${response.statusCode}',
    );
  }

  static Future<List<dynamic>> fetchDoctorEncounters(int patientId) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl/api/DoctorEncounters/patient/$patientId'),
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
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }
    if (response.statusCode == 403) {
      throw Exception('You are not authorized to access this patient.');
    }
    throw Exception(
      'Unable to retrieve encounters. Status: ${response.statusCode}',
    );
  }

  static Future<List<dynamic>> fetchIcd11Codes({String? query}) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final suffix = query == null || query.trim().isEmpty
        ? ''
        : '?query=${Uri.encodeQueryComponent(query.trim())}';
    final response = await http
        .get(
          Uri.parse('$baseUrl/api/DoctorEncounters/icd11$suffix'),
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
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }
    throw Exception(
      'Unable to retrieve ICD-11 codes. Status: ${response.statusCode}',
    );
  }

  static Future<void> createDoctorEncounter({
    required int patientId,
    required int hospitalId,
    required String encounterType,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .post(
          Uri.parse('$baseUrl/api/DoctorEncounters'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'patientId': patientId,
            'hospitalId': hospitalId,
            'encounterType': encounterType,
            'startDateTime': DateTime.now().toUtc().toIso8601String(),
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to create encounter. Status: ${response.statusCode}',
    );
  }

  static Future<void> updateDoctorEncounter({
    required int encounterId,
    required String encounterType,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/api/DoctorEncounters/$encounterId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'encounterType': encounterType}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to update encounter. Status: ${response.statusCode}',
    );
  }

  static Future<void> createDoctorDiagnosis({
    required int encounterId,
    required int icd11CodeId,
    required String primaryFlag,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .post(
          Uri.parse('$baseUrl/api/DoctorEncounters/$encounterId/diagnoses'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'icd11CodeId': icd11CodeId,
            'primaryFlag': primaryFlag,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to add diagnosis. Status: ${response.statusCode}',
    );
  }

  static Future<void> updateDoctorDiagnosis({
    required int diagnosisId,
    required int icd11CodeId,
    required String primaryFlag,
  }) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/api/DoctorEncounters/diagnoses/$diagnosisId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'icd11CodeId': icd11CodeId,
            'primaryFlag': primaryFlag,
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to update diagnosis. Status: ${response.statusCode}',
    );
  }

  static Future<void> deleteDoctorDiagnosis(int diagnosisId) async {
    final token = await DoctorTokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Doctor authentication token not found.');
    }

    final response = await http
        .delete(
          Uri.parse('$baseUrl/api/DoctorEncounters/diagnoses/$diagnosisId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) return;
    if (response.statusCode == 401) {
      await DoctorTokenStorage.deleteToken();
      throw Exception('Doctor session has expired.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to delete diagnosis. Status: ${response.statusCode}',
    );
  }

  static Future<PatientProfile> updateMyProfile({
    required String fullName,
    String? contact,
  }) async {
    final token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in again.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/api/PatientProfile/me'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'fullName': fullName, 'contact': contact}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return PatientProfile.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    if (response.statusCode == 401) {
      await TokenStorage.deleteToken();
      throw Exception('Your session has expired. Please log in again.');
    }

    final data = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
    throw Exception(
      data['message'] ??
          'Unable to update profile. Status: ${response.statusCode}',
    );
  }
}
