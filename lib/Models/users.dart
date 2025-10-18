class Users {
  final int? id;
  final String? name;
  final String? fullName;
  final String? username;
  final String? email;
  final String? mobileNo;
  final DateTime? birthDate;
  final String? location;
  final String? userImage;
  final String? language;
  final String? customUser;
  final String? customIdNumber;
  final String? customPassportNumber;
  final String? customNationality;
  final String? customKafeelName;
  final String? customKafeelAddress;
  final double? customSalary;
  final String? customWorkCity;
  final DateTime? customKsaEnteringDate;
  final String? customJobContract;
  final String? customerSsnPhotoBack;
  final String? customerSsnPhoto;
  final String? iqamaImage;
  final String? customBranch;
  final bool? activeSubscription;
  final String? firebaseToken;
  final String? socketUrl;
  final String? socketToken;

  Users({
    this.id,
    this.name,
    this.fullName,
    this.username,
    this.email,
    this.mobileNo,
    this.birthDate,
    this.location,
    this.userImage,
    this.language,
    this.customUser,
    this.customIdNumber,
    this.customPassportNumber,
    this.customNationality,
    this.customKafeelName,
    this.customKafeelAddress,
    this.customSalary,
    this.customWorkCity,
    this.customKsaEnteringDate,
    this.customJobContract,
    this.customerSsnPhotoBack,
    this.customerSsnPhoto,
    this.iqamaImage,
    this.customBranch,
    this.activeSubscription,
    this.firebaseToken,
    this.socketUrl,
    this.socketToken,
  });

  factory Users.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Users();
    return Users(
      id: json['id'] as int? ?? 1,
      name: json['name'] as String?,
      fullName: json['full_name'] as String?,
      username: json['username'] as String?,
      email: json['email'] as String?,
      mobileNo: json['mobile_no'] as String?,
      birthDate: json['birth_date'] != null
          ? DateTime.tryParse(json['birth_date'].toString())
          : null,
      location: json['location'] as String?,
      userImage: json['user_image'] as String?,
      language: json['language'] as String?,
      customUser: json['custom_user'] as String?,
      customIdNumber: json['custom_id_number'] as String?,
      customPassportNumber: json['custom_passport_number'] as String?,
      customNationality: json['custom_nationality'] as String?,
      customKafeelName: json['custom_kafeel_name'] as String?,
      customKafeelAddress: json['custom_kafeel_address'] as String?,
      customSalary: (json['custom_salary'] as num?)?.toDouble(),
      customWorkCity: json['custom_work_city'] as String?,
      customKsaEnteringDate: json['custom_ksa_entering_date'] != null
          ? DateTime.tryParse(json['custom_ksa_entering_date'].toString())
          : null,
      customJobContract: json['custom_job_contract'] as String?,
      customerSsnPhotoBack: json['custom_customer_ssn_photo_back'] as String?,
      customerSsnPhoto: json['custom_customer_ssn_photo'] as String?,
      iqamaImage: json['custom_iqama_image'] as String?,
      customBranch: json['custom_branch'] as String?,
      activeSubscription: json['ActiveSubscription'] as bool?,
      firebaseToken: json['firebase_token'] as String?,
      socketUrl: json['socket_url'] as String?,
      socketToken: json['socket_token'] as String?,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'full_name': fullName,
      'username': username,
      'email': email,
      'mobile_no': mobileNo,
      'birth_date': birthDate?.toIso8601String(),
      'location': location,
      'user_image': userImage,
      'language': language,
      'custom_user': customUser,
      'custom_id_number': customIdNumber,
      'custom_passport_number': customPassportNumber,
      'custom_nationality': customNationality,
      'custom_kafeel_name': customKafeelName,
      'custom_kafeel_address': customKafeelAddress,
      'custom_salary': customSalary,
      'custom_work_city': customWorkCity,
      'custom_ksa_entering_date': customKsaEnteringDate?.toIso8601String(),
      'custom_job_contract': customJobContract,
      'custom_customer_ssn_photo_back': customerSsnPhotoBack,
      'custom_customer_ssn_photo': customerSsnPhoto,
      'custom_iqama_image': iqamaImage,
      'custom_branch': customBranch,
      'ActiveSubscription': activeSubscription,
      'firebase_token': firebaseToken,
      'socket_url': socketUrl,
      'socket_token': socketToken,
    };
  }
}