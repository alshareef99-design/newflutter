class FamilyMember {
  final String? nameAr;
  final String? nameEn;
  final String? relationType;
  final String? nationalId;
  final String? dateOfBirth;
  final String? nationality;

  FamilyMember({
    this.nameAr,
    this.nameEn,
    this.relationType,
    this.nationalId,
    this.dateOfBirth,
    this.nationality,
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      nameAr: json['name_ar'],
      nameEn: json['name_en'],
      relationType: json['relation_type'],
      nationalId: json['national_id'],
      dateOfBirth: json['date_of_birth'],
      nationality: json['nationality'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'relation_type': relationType,
      'name_ar': nameAr,
      'name_en': nameEn,
      'national_id': nationalId,
      'date_of_birth': dateOfBirth,
      'nationality': nationality,
    };
  }
}
