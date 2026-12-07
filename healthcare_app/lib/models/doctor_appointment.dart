class DoctorAppointment {
  final int appointmentId;
  final int patientId;
  final String patientName;
  final int hospitalId;
  final String hospitalName;
  final String? hospitalDistrict;
  final String? hospitalProvince;
  final DateTime appointmentDateTime;
  final String? status;

  DoctorAppointment({
    required this.appointmentId,
    required this.patientId,
    required this.patientName,
    required this.hospitalId,
    required this.hospitalName,
    this.hospitalDistrict,
    this.hospitalProvince,
    required this.appointmentDateTime,
    this.status,
  });

  factory DoctorAppointment.fromJson(Map<String, dynamic> json) {
    return DoctorAppointment(
      appointmentId: (json['appointmentID'] as num).toInt(),
      patientId: (json['patientID'] as num).toInt(),
      patientName: json['patientName'] ?? '',
      hospitalId: (json['hospitalID'] as num).toInt(),
      hospitalName: json['hospitalName'] ?? '',
      hospitalDistrict: json['hospitalDistrict']?.toString(),
      hospitalProvince: json['hospitalProvince']?.toString(),
      appointmentDateTime: DateTime.parse(
        json['appointmentDateTime'].toString(),
      ),
      status: json['status']?.toString(),
    );
  }
}
