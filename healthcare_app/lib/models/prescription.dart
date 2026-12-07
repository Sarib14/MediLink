class Prescription {
  final int prescriptionId;
  final int encounterId;
  final String? prescribedDate;
  final String? status;
  final String? encounterType;
  final List<PrescriptionMedicine> medicines;

  Prescription({
    required this.prescriptionId,
    required this.encounterId,
    this.prescribedDate,
    this.status,
    this.encounterType,
    required this.medicines,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    return Prescription(
      prescriptionId: (json['prescriptionID'] as num).toInt(),
      encounterId: (json['encounterID'] as num).toInt(),
      prescribedDate: json['prescribedDate']?.toString(),
      status: json['status']?.toString(),
      encounterType: json['encounterType']?.toString(),
      medicines: (json['medicines'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                PrescriptionMedicine.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class PrescriptionMedicine {
  final int prescriptionItemId;
  final String? medicineId;
  final String medicineName;
  final String? dose;
  final String? route;
  final String? frequency;
  final String? duration;

  PrescriptionMedicine({
    required this.prescriptionItemId,
    this.medicineId,
    required this.medicineName,
    this.dose,
    this.route,
    this.frequency,
    this.duration,
  });

  factory PrescriptionMedicine.fromJson(Map<String, dynamic> json) {
    return PrescriptionMedicine(
      prescriptionItemId: (json['prescriptionItemID'] as num).toInt(),
      medicineId: json['medicineID']?.toString(),
      medicineName:
          json['medicineName']?.toString() ??
          'Medicine information unavailable',
      dose: json['dose']?.toString(),
      route: json['route']?.toString(),
      frequency: json['frequency']?.toString(),
      duration: json['duration']?.toString(),
    );
  }
}
