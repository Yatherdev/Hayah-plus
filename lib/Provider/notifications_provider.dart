import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/notification_model.dart';
import '../Services/notifications_db_service.dart';
import '../Utils/app_logger.dart';

/// Provider لإدارة الإشعارات
class NotificationsProvider with ChangeNotifier {
  final NotificationsDbService _service = NotificationsDbService();
  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  NotificationsProvider() {
    _loadNotifications();
  }

  /// تحميل الإشعارات
  Future<void> _loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final result = await _service.getUserNotifications(currentUser.id);
      _notifications = result;
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      
      AppLogger.d('✅ Loaded ${_notifications.length} notifications, ${_unreadCount} unread');
    } catch (e) {
      AppLogger.e('❌ Error loading notifications: $e');
      _notifications = [];
      _unreadCount = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Stream للإشعارات (Real-time)
  Stream<List<NotificationModel>> getNotificationsStream() {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      return Stream.value([]);
    }

    return _service.getUserNotificationsStream(currentUser.id);
  }

  /// تحديث عداد الإشعارات غير المقروءة
  Future<void> refreshUnreadCount() async {
    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser == null) return;

      final count = await _service.getUnreadCount(currentUser.id);
      _unreadCount = count;
      notifyListeners();
    } catch (e) {
      AppLogger.e('❌ Error refreshing unread count: $e');
    }
  }

  /// تمييز إشعار كمقروء
  Future<void> markAsRead(String notificationId) async {
    try {
      await _service.markAsRead(notificationId);
      
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
        _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;
        notifyListeners();
      }
    } catch (e) {
      AppLogger.e('❌ Error marking notification as read: $e');
    }
  }

  /// تمييز جميع الإشعارات كمقروءة
  Future<void> markAllAsRead() async {
    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser == null) return;

      await _service.markAllAsRead(currentUser.id);
      
      _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
      _unreadCount = 0;
      notifyListeners();
      
      AppLogger.d('✅ All notifications marked as read');
    } catch (e) {
      AppLogger.e('❌ Error marking all as read: $e');
    }
  }

  /// حذف إشعار
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _service.deleteNotification(notificationId);
      
      _notifications.removeWhere((n) => n.id == notificationId);
      if (_notifications.any((n) => n.id == notificationId && !n.isRead)) {
        _unreadCount = _unreadCount > 0 ? _unreadCount - 1 : 0;
      }
      notifyListeners();
      
      AppLogger.d('✅ Notification deleted: $notificationId');
    } catch (e) {
      AppLogger.e('❌ Error deleting notification: $e');
      rethrow;
    }
  }

  /// تحديث الإشعارات
  Future<void> refresh() async {
    await _loadNotifications();
  }

  /// إضافة إشعار جديد (يستخدم من NotificationService)
  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    if (!notification.isRead) {
      _unreadCount++;
    }
    notifyListeners();
  }
}
