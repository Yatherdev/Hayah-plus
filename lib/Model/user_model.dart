class UserData {
  final String id;
  final String firstName;
  final String secondName;
  final String email;
  final String phone;
  final String bloodType;
  final String governorate;
  final String center;
  final String village;
  final DateTime? createdAt;
  final String? lastDonate;
  final String fcmToken;

  UserData({
    required this.id,
    required this.firstName,
    required this.secondName,
    required this.email,
    required this.phone,
    required this.bloodType,
    required this.governorate,
    required this.center,
    required this.village,
    required this.fcmToken,
    this.createdAt,
    this.lastDonate,
  });

  factory UserData.fromMap(Map<String, dynamic> data) {
    return UserData(
      id: data['id']?.toString() ?? '',
      firstName: data['first_name'] ?? '',
      secondName: data['second_name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      bloodType: data['blood_type'] ?? '',
      governorate: data['governorate'] ?? '',
      center: data['center'] ?? '',
      village: data['village'] ?? '',
      createdAt: data['created_at'] != null
          ? DateTime.parse(data['created_at'])
          : null,
      lastDonate: data['last_donate'],
      fcmToken: data['fcm_token'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'first_name': firstName,
      'second_name': secondName,
      'email': email,
      'phone': phone,
      'blood_type': bloodType,
      'governorate': governorate,
      'center': center,
      'village': village,
      'last_donate': lastDonate,
      'fcm_token': fcmToken,
    };
  }
}