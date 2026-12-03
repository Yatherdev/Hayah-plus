import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/requests_model.dart';

class RequestValidationUtil {
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// التحقق من إمكانية إنشاء طلب جديد
  /// يرجع null إذا كان مسموح، أو رسالة خطأ إذا كان ممنوع
  static Future<String?> canCreateNewRequest() async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) {
      return 'يجب تسجيل الدخول أولاً';
    }

    try {
      // جلب آخر طلب للمستخدم
      final lastRequest = await _supabase
          .from('requests')
          .select()
          .eq('from_uid', currentUser.id)
          .order('timestamp', ascending: false)
          .limit(1)
          .maybeSingle();

      if (lastRequest == null) {
        // لا يوجد طلبات سابقة - مسموح
        return null;
      }

      final request = RequestModel.fromMap(lastRequest);
      final requestTime = request.timestamp;
      final now = DateTime.now();
      final timeDifference = now.difference(requestTime);

      // التحقق من حالة الطلب
      if (request.status == 'pending' || request.status == 'accepted') {
        // الطلب القديم لم ينته بعد
        return 'يجب إنهاء الطلب السابق أو انتظار 24 ساعة قبل إنشاء طلب جديد';
      }

      // التحقق من مرور 24 ساعة
      if (timeDifference.inHours < 24) {
        final remainingHours = 24 - timeDifference.inHours;
        return 'يجب الانتظار $remainingHours ساعة قبل إنشاء طلب جديد';
      }

      // كل شيء على ما يرام
      return null;
    } catch (e) {
      return 'حدث خطأ أثناء التحقق: $e';
    }
  }

  /// الحصول على الوقت المتبقي قبل إمكانية إنشاء طلب جديد
  static Future<Duration?> getTimeUntilNextRequest() async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) return null;

    try {
      final lastRequest = await _supabase
          .from('requests')
          .select()
          .eq('from_uid', currentUser.id)
          .order('timestamp', ascending: false)
          .limit(1)
          .maybeSingle();

      if (lastRequest == null) return null;

      final request = RequestModel.fromMap(lastRequest);
      final requestTime = request.timestamp;
      final now = DateTime.now();
      final timeDifference = now.difference(requestTime);

      if (timeDifference.inHours >= 24) {
        return null; // يمكن إنشاء طلب جديد
      }

      final remainingHours = 24 - timeDifference.inHours;
      return Duration(hours: remainingHours);
    } catch (e) {
      return null;
    }
  }
}

