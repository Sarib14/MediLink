class LabResult {
  final int resultId;
  final int labOrderId;
  final int encounterId;
  final String? encounterType;
  final int testId;
  final String testName;
  final String? specimenType;
  final String? orderDateTime;
  final String? resultValue;
  final String? units;
  final String? referenceRange;
  final String? resultStatus;
  final String? resultDateTime;

  LabResult({
    required this.resultId,
    required this.labOrderId,
    required this.encounterId,
    this.encounterType,
    required this.testId,
    required this.testName,
    this.specimenType,
    this.orderDateTime,
    this.resultValue,
    this.units,
    this.referenceRange,
    this.resultStatus,
    this.resultDateTime,
  });

  factory LabResult.fromJson(Map<String, dynamic> json) {
    return LabResult(
      resultId: (json['resultID'] as num).toInt(),
      labOrderId: (json['labOrderID'] as num).toInt(),
      encounterId: (json['encounterID'] as num).toInt(),
      encounterType: json['encounterType']?.toString(),
      testId: (json['testID'] as num).toInt(),
      testName: json['testName']?.toString() ?? '',
      specimenType: json['specimenType']?.toString(),
      orderDateTime: json['orderDateTime']?.toString(),
      resultValue: json['resultValue']?.toString(),
      units: json['units']?.toString(),
      referenceRange: json['referenceRange']?.toString(),
      resultStatus: json['resultStatus']?.toString(),
      resultDateTime: json['resultDateTime']?.toString(),
    );
  }
}
