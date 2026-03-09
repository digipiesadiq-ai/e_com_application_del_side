class DeliveryPartnerModel {
  final String uid;
  final String phone;
  final String firstName;
  final String lastName;
  final String fatherName;
  final String dob;
  final String whatsappPhone;
  final String secondaryPhone;
  final String bloodGroup;
  final String city;
  final String address;
  final List<String> languages;
  final String profilePhotoUrl;
  final String referralCode;
  final Map<String, String> documentUrls;
  final Map<String, String> documentStatus;
  final String registrationStatus;
  final String rejectionReason;

  DeliveryPartnerModel({
    required this.uid,
    required this.phone,
    this.firstName = '',
    this.lastName = '',
    this.fatherName = '',
    this.dob = '',
    this.whatsappPhone = '',
    this.secondaryPhone = '',
    this.bloodGroup = '',
    this.city = '',
    this.address = '',
    this.languages = const [],
    this.profilePhotoUrl = '',
    this.referralCode = '',
    this.documentUrls = const {},
    this.documentStatus = const {},
    this.registrationStatus = 'pending',
    this.rejectionReason = "",
  });

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'phone': phone,
    'firstName': firstName,
    'lastName': lastName,
    'fatherName': fatherName,
    'dob': dob,
    'whatsappPhone': whatsappPhone,
    'secondaryPhone': secondaryPhone,
    'bloodGroup': bloodGroup,
    'city': city,
    'address': address,
    'languages': languages,
    'profilePhotoUrl': profilePhotoUrl,
    'referralCode': referralCode,
    'documentUrls': documentUrls,
    'documentStatus': documentStatus,
    'registrationStatus': registrationStatus,
    "rejectionReason": rejectionReason,
  };

  factory DeliveryPartnerModel.fromMap(Map<String, dynamic> map) {
    return DeliveryPartnerModel(
      uid: map['uid'] ?? '',
      phone: map['phone'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      fatherName: map['fatherName'] ?? '',
      dob: map['dob'] ?? '',
      whatsappPhone: map['whatsappPhone'] ?? '',
      secondaryPhone: map['secondaryPhone'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      city: map['city'] ?? '',
      address: map['address'] ?? '',
      languages: List<String>.from(map['languages'] ?? []),
      profilePhotoUrl: map['profilePhotoUrl'] ?? '',
      referralCode: map['referralCode'] ?? '',
      documentUrls: Map<String, String>.from(map['documentUrls'] ?? {}),
      documentStatus: Map<String, String>.from(map['documentStatus'] ?? {}),
      registrationStatus: map['registrationStatus'] ?? 'pending',
      rejectionReason: map["rejectionReason "] ?? '',
    );
  }

  DeliveryPartnerModel copyWith({
    String? firstName,
    String? lastName,
    String? fatherName,
    String? dob,
    String? whatsappPhone,
    String? secondaryPhone,
    String? bloodGroup,
    String? city,
    String? address,
    List<String>? languages,
    String? profilePhotoUrl,
    String? referralCode,
    Map<String, String>? documentUrls,
    Map<String, String>? documentStatus,
    String? registrationStatus,
    String? rejectionReason,
  }) {
    return DeliveryPartnerModel(
      uid: uid,
      phone: phone,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      fatherName: fatherName ?? this.fatherName,
      dob: dob ?? this.dob,
      whatsappPhone: whatsappPhone ?? this.whatsappPhone,
      secondaryPhone: secondaryPhone ?? this.secondaryPhone,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      city: city ?? this.city,
      address: address ?? this.address,
      languages: languages ?? this.languages,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      referralCode: referralCode ?? this.referralCode,
      documentUrls: documentUrls ?? this.documentUrls,
      documentStatus: documentStatus ?? this.documentStatus,
      registrationStatus: registrationStatus ?? this.registrationStatus,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }
}
