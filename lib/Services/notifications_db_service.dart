import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/notification_model.dart';
import '../Utils/app_logger.dart';

/// خدمة للتعامل مع جدول الإشعارات في Supabase
class NotificationsDbService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// جلب جميع إشعارات المستخدم
  Future<List<NotificationModel>> getUserNotifications(String userId) async {
    try {
      final response = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(100);

      return (response as List)
          .map((item) => NotificationModel.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      AppLogger.e('❌ Error getting user notifications: $e');
      return [];
    }
  }

  /// Stream للإشعارات (Real-time)
  Stream<List<NotificationModel>> getUserNotificationsStream(String userId) {
    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) {
          return data
              .map((item) => NotificationModel.fromMap(item as Map<String, dynamic>))
              .toList();
        });
  }

  /// جلب عدد الإشعارات غير المقروءة
  Future<int> getUnreadCount(String userId) async {
    try {
      final response = await _supabase
          .from('notifications')
          .select('id')
          .eq('user_id', userId)
          .eq('is_read', false);

      // حساب العدد من النتائج
      return (response as List).length;
    } catch (e) {
      AppLogger.e('❌ Error getting unread count: $e');
      return 0;
    }
  }

  /// حفظ إشعار جديد في قاعدة البيانات
  Future<String?> saveNotification({
    required String userId,
    required String title,
    required String body,
    required String type,
    String? requestId,
    String? payload,
  }) async {
    try {
      final response = await _supabase
          .from('notifications')
          .insert({
            'user_id': userId,
            'title': title,
            'body': body,
            'type': type,
            'request_id': requestId,
            'payload': payload,
            'is_read': false,
          })
          .select('id')
          .maybeSingle();

      if (response == null) {
        AppLogger.e('❌ Failed to save notification: response is null');
        return null;
      }

      final id = (response as Map<String, dynamic>)['id'] as String;
      AppLogger.d('✅ Notification saved: $id');
      return id;
    } catch (e) {
      AppLogger.e('❌ Error saving notification: $e');
      return null;
    }
  }

  /// تمييز إشعار كمقروء
  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
      
      AppLogger.d('✅ Notification marked as read: $notificationId');
    } catch (e) {
      AppLogger.e('❌ Error marking notification as read: $e');
      rethrow;
    }
  }

  /// تمييز جميع الإشعارات كمقروءة
  Future<void> markAllAsRead(String userId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
      
      AppLogger.d('✅ All notifications marked as read for user: $userId');
    } catch (e) {
      AppLogger.e('❌ Error marking all as read: $e');
      rethrow;
    }
  }

  /// حذف إشعار
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .delete()
          .eq('id', notificationId);
      
      AppLogger.d('✅ Notification deleted: $notificationId');
    } catch (e) {
      AppLogger.e('❌ Error deleting notification: $e');
      rethrow;
    }
  }

  /// حذف جميع الإشعارات المقروءة
  Future<void> deleteAllRead(String userId) async {
    try {
      await _supabase
          .from('notifications')
          .delete()
          .eq('user_id', userId)
          .eq('is_read', true);
      
      AppLogger.d('✅ All read notifications deleted for user: $userId');
    } catch (e) {
      AppLogger.e('❌ Error deleting all read: $e');
      rethrow;
    }
  }
}
