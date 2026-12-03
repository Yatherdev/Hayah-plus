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

  /// جلب جميع حالات الطلبات لـ list من المتبرعين دفعة واحدة
  Future<Map<String, String>> getDonorsStatuses({
    required String fromUserId,
    required List<String> toUserIds,
    String? requestId,
  }) async {
    final Map<String, String> statuses = {};

    try {
      if (requestId != null && requestId.isNotEmpty) {
        // إذا كان هناك requestId، اجلب جميع الطلبات المرتبطة به
        // استخدام حلقة للفلترة على client side لأن .in_() غير متوفر
        for (final toUserId in toUserIds) {
          final requests = await _supabase
              .from('requests')
              .select('to_uid, status')
              .eq('from_uid', fromUserId)
              .eq('to_uid', toUserId)
              .limit(1);

          if (requests.isNotEmpty) {
            final req = requests.first;
            final toUid = req['to_uid'] as String;
            final status = req['status'] as String;
            statuses[toUid] = status;
          }
        }
      } else {
        // البحث عن آخر طلب لكل متبرع
        for (final toUserId in toUserIds) {
          final status = await getDonorStatus(
            fromUserId: fromUserId,
            toUserId: toUserId,
          );
          if (status != null) {
            statuses[toUserId] = status;
          }
        }
      }
    } catch (e) {
      AppLogger.e('Error getting donors statuses: $e');
    }

    return statuses;
  }
}

