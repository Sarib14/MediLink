class Hospital {
  final int hospitalId;
  final int? regulatorId;
  final String name;
  final String? facilityType;
  final String? careLevel;
  final String? ownership;
  final String? address;
  final String? district;
  final String? provinceRegion;

  Hospital({
    required this.hospitalId,
    this.regulatorId,
    required this.name,
    this.facilityType,
    this.careLevel,
    this.ownership,
    this.address,
    this.district,
    this.provinceRegion,
  });

  factory Hospital.fromJson(Map<String, dynamic> json) {
    return Hospital(
      hospitalId: json['hospitalID'],
      regulatorId: json['regulatorID'],
      name: json['name'],
      facilityType: json['facilityType'],
      careLevel: json['careLevel'],
      ownership: json['ownership'],
      address: json['address'],
      district: json['district'],
      provinceRegion: json['provinceRegion'],
    );
  }
}
