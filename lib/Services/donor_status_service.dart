import 'package:supabase_flutter/supabase_flutter.dart';
import '../Utils/app_logger.dart';

/// خدمة لجلب حالة المتبرعين (pending/accepted/rejected)
class DonorStatusService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// جلب حالة الطلب بين المستخدم الحالي ومتبرع معين
  /// ترجع: 'pending', 'accepted', 'rejected', أو null إذا لم يكن هناك طلب
  Future<String?> getDonorStatus({
    required String fromUserId,
    required String toUserId,
    String? requestId,
  }) async {
    try {
      // إذا كان هناك requestId، استخدمه مباشرة
      if (requestId != null && requestId.isNotEmpty) {
        final request = await _supabase
            .from('requests')
            .select('status, from_uid, to_uid')
            .eq('id', requestId)
            .maybeSingle();

        if (request != null) {
          // تحقق من أن هذا هو الطلب الصحيح
          if ((request['from_uid'] == fromUserId && request['to_uid'] == toUserId) ||
              (request['from_uid'] == toUserId && request['to_uid'] == fromUserId)) {
            return request['status'] as String?;
          }
        }
      }

      // البحث عن آخر طلب بين المستخدمين
      final requests = await _supabase
          .from('requests')
          .select('status')
          .or('and(from_uid.eq.$fromUserId,to_uid.eq.$toUserId),and(from_uid.eq.$toUserId,to_uid.eq.$fromUserId)')
          .order('timestamp', ascending: false)
          .limit(1);

      if (requests.isNotEmpty) {
        return requests.first['status'] as String?;
      }

      return null;
    } catch (e) {
      AppLogger.e('Error getting donor status: $e');
      return null;
    }
  }

  /// جلب جميع حالات الطلبات لـ list من المتبرعين بدفعة واحدة
  /// استعلام واحد بدل N+1 — آخر طلب لكل متبرع (الأحدث أولاً)
  Future<Map<String, String>> getDonorsStatuses({
    required String fromUserId,
    required List<String> toUserIds,
    String? requestId,
  }) async {
    final Map<String, String> statuses = {};

    try {
      if (toUserIds.isEmpty) return statuses;

      final rows = await _supabase
          .from('requests')
          .select('to_uid, status')
          .eq('from_uid', fromUserId)
          .inFilter('to_uid', toUserIds)
          .order('timestamp', ascending: false);

      // الصفوف مرتبة من الأحدث للأقدم — أول ظهور لكل متبرع هو آخر طلب
      for (final row in rows) {
        final toUid = row['to_uid'] as String;
        if (!statuses.containsKey(toUid)) {
          statuses[toUid] = row['status'] as String;
        }
      }
    } catch (e) {
      AppLogger.e('Error getting donors statuses: $e');
    }

    return statuses;
  }
}

