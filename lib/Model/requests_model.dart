class RequestModel {
  final String id;
  final String fromUid;
  final String toUid;
  final String bloodType;
  final String message;
  final String status;
  final DateTime timestamp;
  final DateTime updatedAt; // ✅ جديد
  final String fromName;
  final String fromPhone;
  final String fromGovernorate;
  final String fromCenter;
  final String fromVillage;
  final String toName;
  final String toPhone;
  final String toGovernorate;
  final String toCenter;
  final String toVillage;

  RequestModel({
    required this.id,
    required this.fromUid,
    required this.toUid,
    required this.bloodType,
    required this.message,
    required this.status,
    required this.timestamp,
    required this.updatedAt, // ✅ مطلوب
    required this.fromName,
    required this.fromPhone,
    required this.fromGovernorate,
    required this.fromCenter,
    required this.fromVillage,
    required this.toName,
    required this.toPhone,
    required this.toGovernorate,
    required this.toCenter,
    required this.toVillage,
  });

  /// ✅ بديل fromSnapshot ل Supabase
  factory RequestModel.fromMap(Map<String, dynamic> data) {
    return RequestModel(
      id: data['id']?.toString() ?? '',
      fromUid: data['from_uid'] ?? '',
      toUid: data['to_uid'] ?? '',
      bloodType: data['blood_type'] ?? '',
      message: data['message'] ?? '',
      status: data['status'] ?? 'pending',
      timestamp: data['timestamp'] != null
          ? DateTime.parse(data['timestamp'])
          : DateTime.now(),
      updatedAt: data['updated_at'] != null // ✅ جديد
          ? DateTime.parse(data['updated_at'])
          : (data['timestamp'] != null
          ? DateTime.parse(data['timestamp'])
          : DateTime.now()),
      fromName: data['from_name'] ?? '',
      fromPhone: data['from_phone'] ?? '',
      fromGovernorate: data['from_governorate'] ?? '',
      fromCenter: data['from_center'] ?? '',
      fromVillage: data['from_village'] ?? '',
      toName: data['to_name'] ?? '',
      toPhone: data['to_phone'] ?? '',
      toGovernorate: data['to_governorate'] ?? '',
      toCenter: data['to_center'] ?? '',
      toVillage: data['to_village'] ?? '',
    );
  }

  /// ✅ لتحويل البيانات عند الإرسال لـ Supabase
  Map<String, dynamic> toMap() {
    return {
      'from_uid': fromUid,
      'to_uid': toUid,
      'blood_type': bloodType,
      'message': message,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(), // ✅ جديد
      'from_name': fromName,
      'from_phone': fromPhone,
      'from_governorate': fromGovernorate,
      'from_center': fromCenter,
      'from_village': fromVillage,
      'to_name': toName,
      'to_phone': toPhone,
      'to_governorate': toGovernorate,
      'to_center': toCenter,
      'to_village': toVillage,
    };
  }
}