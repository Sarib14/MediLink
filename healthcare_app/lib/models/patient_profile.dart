class PatientProfile {
  final int patientId;
  final String fullName;
  final String? nationalMRNumber;
  final String? dateOfBirth;
  final String? contact;
  final String? identityVerificationStatus;

  PatientProfile({
    required this.patientId,
    required this.fullName,
    this.nationalMRNumber,
    this.dateOfBirth,
    this.contact,
    this.identityVerificationStatus,
  });

  factory PatientProfile.fromJson(Map<String, dynamic> json) {
    return PatientProfile(
      patientId: (json['patientID'] as num).toInt(),
      fullName: json['fullName'] ?? '',
      nationalMRNumber: json['nationalMRNumber']?.toString(),
      dateOfBirth: json['dateOfBirth']?.toString(),
      contact: json['contact']?.toString(),
      identityVerificationStatus: json['identityVerificationStatus']
          ?.toString(),
    );
  }
}
