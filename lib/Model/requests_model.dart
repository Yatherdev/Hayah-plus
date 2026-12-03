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
  final String fromGovernorate;
  final String fromCenter;
  final String fromVillage;
  final String toName;
  final String toGovernorate;
  final String toCenter;
  final String toVillage;
  final String? patientName;
  final String? hospitalName;
  final int bagsCount;
  final int remainingBags;
  final String? needId; // معرّف الاحتياج — يجمع كل طلبات نفس الحاجة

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
    required this.fromGovernorate,
    required this.fromCenter,
    required this.fromVillage,
    required this.toName,
    required this.toGovernorate,
    required this.toCenter,
    required this.toVillage,
    this.patientName,
    this.hospitalName,
    this.bagsCount = 1,
    this.remainingBags = 1,
    this.needId,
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
      fromGovernorate: data['from_governorate'] ?? '',
      fromCenter: data['from_center'] ?? '',
      fromVillage: data['from_village'] ?? '',
      toName: data['to_name'] ?? '',
      toGovernorate: data['to_governorate'] ?? '',
      toCenter: data['to_center'] ?? '',
      toVillage: data['to_village'] ?? '',
      patientName: data['patient_name'],
      hospitalName: data['hospital_name'],
      bagsCount: data['bags_count'] ?? 1,
      remainingBags: data['remaining_bags'] ?? 1,
      needId: data['need_id']?.toString(),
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
      'from_governorate': fromGovernorate,
      'from_center': fromCenter,
      'from_village': fromVillage,
      'to_name': toName,
      'to_governorate': toGovernorate,
      'to_center': toCenter,
      'to_village': toVillage,
      if (patientName != null) 'patient_name': patientName,
      if (hospitalName != null) 'hospital_name': hospitalName,
      'bags_count': bagsCount,
      'remaining_bags': remainingBags,
      if (needId != null) 'need_id': needId,
    };
  }
}