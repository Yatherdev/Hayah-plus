import 'package:supabase_flutter/supabase_flutter.dart';

/// Service مخصص للاتصالات والطلبات
class CommunicationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// إرسال طلب تبرع عبر RPC.
  /// الـ RPC بيجيب بيانات الطرفين من قاعدة البيانات (SECURITY DEFINER)
  /// وبيتأكد من عدم وجود طلب مكرر — مفيش اعتماد على RLS لقراءة
  /// بيانات مستخدمين آخرين.
  ///
  /// بيرجع null عند النجاح، أو رسالة خطأ جاهزة للعرض عند الفشل.
  Future<String?> sendDonationRequest({
    required String toUid,
    required String bloodType,
    String? message,
    String? patientName,
    String? hospitalName,
    int bagsCount = 1,
    String? needId,
  }) async {
    try {
      if (_supabase.auth.currentUser == null) {
        return 'يجب تسجيل الدخول لإرسال الطلب';
      }

      await _supabase.rpc('send_donation_request', params: {
        'p_to_uid': toUid,
        'p_blood_type': bloodType,
        'p_message': message,
        'p_patient_name': patientName,
        'p_hospital_name': hospitalName,
        'p_bags_count': bagsCount,
        'p_need_id': needId,
      });

      return null;
    } on PostgrestException catch (e) {
      return _mapRpcError(e);
    } catch (e) {
      return 'حدث خطأ أثناء إرسال الطلب';
    }
  }

  String _mapRpcError(PostgrestException e) {
    final msg = e.message;
    if (msg.contains('duplicate_request')) {
      return 'تم إرسال طلب سابق لهذا المتبرع بالفعل';
    }
    if (msg.contains('donor_not_found')) {
      return 'لم يتم العثور على بيانات المتبرع';
    }
    if (msg.contains('self_request')) {
      return 'لا يمكنك إرسال طلب تبرع لنفسك';
    }
    if (msg.contains('not_authenticated')) {
      return 'يجب تسجيل الدخول لإرسال الطلب';
    }
    if (msg.contains('rate_limited')) {
      return 'تم إرسال عدد كبير من الطلبات، حاول لاحقاً';
    }
    return 'حدث خطأ أثناء إرسال الطلب';
  }

  /// إرسال إشعار (للمستقبل)
  Future<void> sendNotification({
    required String toUid,
    required String title,
    required String body,
  }) async {
    try {
      // TODO: Implement push notification
    } catch (e) {
      // no-op
    }
  }

  /// التحقق من تسجيل الدخول
  bool isLoggedIn() {
    return _supabase.auth.currentUser != null;
  }

  /// الحصول على معرف المستخدم الحالي
  String? getCurrentUserId() {
    return _supabase.auth.currentUser?.id;
  }
}
