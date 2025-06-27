class FamilyMember {
  final String? name;
  final String? fullName;
  final String? idNumber;
  final String? relation;
  final String? gender;
  final String? birthDate;

  FamilyMember({
    this.name,
    this.fullName,
    this.idNumber,
    this.relation,
    this.gender,
    this.birthDate,
  });

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      name: json['name'],
      fullName: json['full_name'],
      idNumber: json['id_number'],
      relation: json['relation'],
      gender: json['gender'],
      birthDate: json['birth_date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'full_name': fullName,
      'id_number': idNumber,
      'relation': relation,
      'gender': gender,
      'birth_date': birthDate,
    };
  }
}
