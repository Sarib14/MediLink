class MedicalRecord {
  final int encounterId;
  final String? encounterType;
  final String? startDateTime;
  final String? endDateTime;
  final String hospitalName;
  final String? hospitalDistrict;
  final String? hospitalProvince;
  final List<MedicalDiagnosis> diagnoses;

  MedicalRecord({
    required this.encounterId,
    this.encounterType,
    this.startDateTime,
    this.endDateTime,
    required this.hospitalName,
    this.hospitalDistrict,
    this.hospitalProvince,
    required this.diagnoses,
  });

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    return MedicalRecord(
      encounterId: (json['encounterID'] as num).toInt(),
      encounterType: json['encounterType']?.toString(),
      startDateTime: json['startDateTime']?.toString(),
      endDateTime: json['endDateTime']?.toString(),
      hospitalName: json['hospitalName'] ?? '',
      hospitalDistrict: json['hospitalDistrict']?.toString(),
      hospitalProvince: json['hospitalProvince']?.toString(),

      diagnoses: (json['diagnoses'] as List<dynamic>? ?? [])
          .map(
            (item) => MedicalDiagnosis.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class MedicalDiagnosis {
  final int diagnosisId;
  final String? primaryFlag;
  final String icd11Identifier;
  final String icd11Title;
  final String icd11Release;

  MedicalDiagnosis({
    required this.diagnosisId,
    this.primaryFlag,
    required this.icd11Identifier,
    required this.icd11Title,
    required this.icd11Release,
  });

  factory MedicalDiagnosis.fromJson(Map<String, dynamic> json) {
    return MedicalDiagnosis(
      diagnosisId: (json['diagnosisID'] as num).toInt(),
      primaryFlag: json['primaryFlag']?.toString(),
      icd11Identifier: json['icd11Identifier'] ?? '',
      icd11Title: json['icd11Title'] ?? '',
      icd11Release: json['icd11Release'] ?? '',
    );
  }
}
