class DoctorMedicine {
  final String medicineId;
  final String medicineName;

  const DoctorMedicine({required this.medicineId, required this.medicineName});

  factory DoctorMedicine.fromJson(Map<String, dynamic> json) {
    return DoctorMedicine(
      medicineId: json['medicineID']?.toString() ?? '',
      medicineName: json['medicineName']?.toString() ?? '',
    );
  }
}

class DoctorPrescription {
  final int prescriptionId;
  final int encounterId;
  final String? prescribedDate;
  final String? status;
  final String? prescriberName;
  final List<DoctorPrescriptionItem> items;

  const DoctorPrescription({
    required this.prescriptionId,
    required this.encounterId,
    this.prescribedDate,
    this.status,
    this.prescriberName,
    required this.items,
  });

  factory DoctorPrescription.fromJson(Map<String, dynamic> json) {
    return DoctorPrescription(
      prescriptionId: (json['prescriptionID'] as num).toInt(),
      encounterId: (json['encounterID'] as num).toInt(),
      prescribedDate: json['prescribedDate']?.toString(),
      status: json['status']?.toString(),
      prescriberName: json['prescriberName']?.toString(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                DoctorPrescriptionItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class DoctorPrescriptionItem {
  final int prescriptionItemId;
  final String? medicineId;
  final String? medicineName;
  final String? dose;
  final String? route;
  final String? frequency;
  final String? duration;

  const DoctorPrescriptionItem({
    required this.prescriptionItemId,
    this.medicineId,
    this.medicineName,
    this.dose,
    this.route,
    this.frequency,
    this.duration,
  });

  factory DoctorPrescriptionItem.fromJson(Map<String, dynamic> json) {
    return DoctorPrescriptionItem(
      prescriptionItemId: (json['prescriptionItemID'] as num).toInt(),
      medicineId: json['medicineID']?.toString(),
      medicineName: json['medicineName']?.toString(),
      dose: json['dose']?.toString(),
      route: json['route']?.toString(),
      frequency: json['frequency']?.toString(),
      duration: json['duration']?.toString(),
    );
  }
}
