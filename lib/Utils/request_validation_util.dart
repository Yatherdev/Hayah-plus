import 'package:supabase_flutter/supabase_flutter.dart';

class RequestValidationUtil {
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// أقصى عدد احتياجات نشطة في نفس الوقت — يمنع السبام
  /// مع السماح بأكتر من حاجة (فصائل/مرضى مختلفين)
  static const int _maxActiveNeeds = 3;

  /// تهدئة بين الاحتياجات: بعد ما حاجة تخلص لازم 24 ساعة
  /// قبل ما تبدأ حاجة جديدة
  static const Duration _cooldown = Duration(hours: 24);

  /// المفتاح الموحّد للاحتياج — لازم يطابق
  /// MyRequestCard.needKeyOf عشان نفس التجميع
  static String _needKey(Map<String, dynamic> r) {
    final needId = r['need_id']?.toString();
    if (needId != null && needId.isNotEmpty) return needId;
    return 'need|${r['patient_name']}|${r['hospital_name']}|'
        '${r['blood_type']}|${r['bags_count']}';
  }

  /// التحقق من إمكانية إنشاء طلب جديد
  /// يرجع null إذا كان مسموح، أو رسالة خطأ إذا كان ممنوع
  ///
  /// القاعدة الجديدة: المستخدم يقدر يكون عنده أكتر من احتياج نشط
  /// (فصيلة مختلفة أو مريض مختلف) — بنمنع بس:
  ///  1. تجاوز الحد الأقصى للاحتياجات النشطة
  ///  2. بدء حاجة جديدة قبل مرور 24 ساعة على آخر حاجة خلصت
  static Future<String?> canCreateNewRequest() async {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) {
      return 'يجب تسجيل الدخول أولاً';
    }

    try {
      // آخر 100 طلب صادر — كفاية لتجميع الاحتياجات النشطة
      final rows = await _supabase
          .from('requests')
          .select(
              'id, status, remaining_bags, timestamp, updated_at, '
              'patient_name, hospital_name, blood_type, bags_count, need_id')
          .eq('from_uid', currentUser.id)
          .order('timestamp', ascending: false)
          .limit(100);

      if (rows.isEmpty) return null; // لا طلبات سابقة — مسموح

      // تجميع الصفوف في احتياجات
      final needs = <String, List<Map<String, dynamic>>>{};
      for (final r in rows) {
        needs.putIfAbsent(_needKey(r), () => []).add(r);
      }

      bool needIsActive(List<Map<String, dynamic>> group) {
        return group.any((r) {
          if (r['status'] == 'pending') return true;
          // accepted مع باقي أكياس = لسه نشط
          if (r['status'] == 'accepted') {
            return (r['remaining_bags'] as num? ?? 1) > 0;
          }
          return false;
        });
      }

      DateTime lastActivity(List<Map<String, dynamic>> group) {
        DateTime latest = DateTime.fromMillisecondsSinceEpoch(0);
        for (final r in group) {
          for (final col in ['updated_at', 'timestamp']) {
            final v = r[col];
            if (v is String) {
              final d = DateTime.tryParse(v);
              if (d != null && d.isAfter(latest)) latest = d;
            }
          }
        }
        return latest;
      }

      var activeCount = 0;
      var hasRecentFinished = false;
      final now = DateTime.now();

      for (final group in needs.values) {
        if (needIsActive(group)) {
          activeCount++;
        } else {
          final last = lastActivity(group);
          if (now.difference(last) < _cooldown) {
            hasRecentFinished = true;
          }
        }
      }

      if (activeCount >= _maxActiveNeeds) {
        return 'لديك $_maxActiveNeeds احتياجات نشطة — أنهِ واحداً منها أولاً';
      }
      if (hasRecentFinished) {
        return 'يجب الانتظار 24 ساعة بعد انتهاء آخر احتياج قبل بدء جديد';
      }

      return null;
    } catch (e) {
      return 'حدث خطأ أثناء التحقق: $e';
    }
  }

  /// الحصول على الوقت المتبقي قبل إمكانية إنشاء طلب جديد
  /// (أقرب حاجة خلصت خلال 24 ساعة)
  static Future<Duration?> getTimeUntilNextRequest() async {
    final err = await canCreateNewRequest();
    if (err == null) return null;
    return _cooldown; // تقريبي — الرسالة نفسها بتوضح القاعدة
  }
}
