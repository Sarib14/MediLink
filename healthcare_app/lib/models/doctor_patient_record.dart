class DoctorPatientRecord {
  final int patientId;
  final String fullName;
  final String? nationalMrNumber;
  final String? dateOfBirth;
  final List<DoctorEncounterRecord> encounters;

  const DoctorPatientRecord({
    required this.patientId,
    required this.fullName,
    this.nationalMrNumber,
    this.dateOfBirth,
    required this.encounters,
  });

  factory DoctorPatientRecord.fromJson(Map<String, dynamic> json) {
    return DoctorPatientRecord(
      patientId: (json['patientID'] as num).toInt(),
      fullName: json['fullName']?.toString() ?? '',
      nationalMrNumber: json['nationalMRNumber']?.toString(),
      dateOfBirth: json['dateOfBirth']?.toString(),
      encounters: (json['encounters'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                DoctorEncounterRecord.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class DoctorEncounterRecord {
  final int encounterId;
  final String? encounterType;
  final String? startDateTime;
  final String? endDateTime;
  final String hospitalName;
  final String? hospitalDistrict;
  final String? hospitalProvince;
  final List<DoctorRecordDiagnosis> diagnoses;

  const DoctorEncounterRecord({
    required this.encounterId,
    this.encounterType,
    this.startDateTime,
    this.endDateTime,
    required this.hospitalName,
    this.hospitalDistrict,
    this.hospitalProvince,
    required this.diagnoses,
  });

  factory DoctorEncounterRecord.fromJson(Map<String, dynamic> json) {
    return DoctorEncounterRecord(
      encounterId: (json['encounterID'] as num).toInt(),
      encounterType: json['encounterType']?.toString(),
      startDateTime: json['startDateTime']?.toString(),
      endDateTime: json['endDateTime']?.toString(),
      hospitalName: json['hospitalName']?.toString() ?? '',
      hospitalDistrict: json['hospitalDistrict']?.toString(),
      hospitalProvince: json['hospitalProvince']?.toString(),
      diagnoses: (json['diagnoses'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                DoctorRecordDiagnosis.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class DoctorRecordDiagnosis {
  final int diagnosisId;
  final String? primaryFlag;
  final String icd11Identifier;
  final String icd11Title;
  final String icd11Release;

  const DoctorRecordDiagnosis({
    required this.diagnosisId,
    this.primaryFlag,
    required this.icd11Identifier,
    required this.icd11Title,
    required this.icd11Release,
  });

  factory DoctorRecordDiagnosis.fromJson(Map<String, dynamic> json) {
    return DoctorRecordDiagnosis(
      diagnosisId: (json['diagnosisID'] as num).toInt(),
      primaryFlag: json['primaryFlag']?.toString(),
      icd11Identifier: json['icd11Identifier']?.toString() ?? '',
      icd11Title: json['icd11Title']?.toString() ?? '',
      icd11Release: json['icd11Release']?.toString() ?? '',
    );
  }
}
