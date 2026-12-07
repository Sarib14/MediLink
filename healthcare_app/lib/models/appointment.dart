class Appointment {
  final int appointmentId;
  final int patientId;
  final int hospitalId;
  final String hospitalName;
  final String? hospitalDistrict;
  final String? hospitalProvince;
  final int doctorStaffId;
  final String doctorName;
  final String? doctorContact;
  final String? appointmentDateTime;
  final String? status;
  final int? encounterId;
  final String? encounterType;

  Appointment({
    required this.appointmentId,
    required this.patientId,
    required this.hospitalId,
    required this.hospitalName,
    this.hospitalDistrict,
    this.hospitalProvince,
    required this.doctorStaffId,
    required this.doctorName,
    this.doctorContact,
    this.appointmentDateTime,
    this.status,
    this.encounterId,
    this.encounterType,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      appointmentId: (json['appointmentID'] as num).toInt(),
      patientId: (json['patientID'] as num).toInt(),
      hospitalId: (json['hospitalID'] as num).toInt(),
      hospitalName: json['hospitalName']?.toString() ?? '',
      hospitalDistrict: json['hospitalDistrict']?.toString(),
      hospitalProvince: json['hospitalProvince']?.toString(),
      doctorStaffId: (json['doctorStaffID'] as num).toInt(),
      doctorName: json['doctorName']?.toString() ?? '',
      doctorContact: json['doctorContact']?.toString(),
      appointmentDateTime: json['appointmentDateTime']?.toString(),
      status: json['status']?.toString(),
      encounterId: json['encounterID'] == null
          ? null
          : (json['encounterID'] as num).toInt(),
      encounterType: json['encounterType']?.toString(),
    );
  }
}
