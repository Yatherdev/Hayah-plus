import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/notification_model.dart';
import '../Services/notifications_db_service.dart';
import '../Utils/app_logger.dart';

/// Provider لإدارة الإشعارات
///
/// المصدر الوحيد للحالة هو الـ realtime stream على جدول notifications —
/// كده عداد "غير المقروء" في الـ AppBar والصفحة بيقرأوا نفس الداتا
/// ومفيش استعلام مكرر للعدّ.
class NotificationsProvider with ChangeNotifier {
  final NotificationsDbService _service = NotificationsDbService();
  final SupabaseClient _supabase = Supabase.instance.client;

  List<NotificationModel> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _activeUserId;

  StreamSubscription<List<NotificationModel>>? _streamSubscription;
  StreamSubscription<AuthState>? _authSubscription;

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  NotificationsProvider() {
    _authSubscription = _supabase.auth.onAuthStateChange.listen((state) {
      final uid = state.session?.user.id;
      if (uid == null) {
        _stopListening();
        _activeUserId = null;
        _notifications = [];
        _unreadCount = 0;
        _isLoading = false;
        notifyListeners();
      } else if (uid != _activeUserId) {
        _activeUserId = uid;
        _subscribeToNotifications(uid);
      }
    });

    final currentUid = _supabase.auth.currentUser?.id;
    if (currentUid != null) {
      _activeUserId = currentUid;
      _subscribeToNotifications(currentUid);
    }
  }

  void _subscribeToNotifications(String userId) {
    _streamSubscription?.cancel();
    _isLoading = _notifications.isEmpty;
    notifyListeners();

    _streamSubscription = _service
        .getUserNotificationsStream(userId)
        .listen(
      (list) {
        _notifications = list;
        _unreadCount = list.where((n) => !n.isRead).length;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        AppLogger.e('❌ Error in notifications stream: $e');
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void _stopListening() {
    _streamSubscription?.cancel();
    _streamSubscription = null;
  }

  /// تحديث الإشعارات — إعادة الاشتراك في الـ stream يجبره على إعادة الجلب
  Future<void> refresh() async {
    final uid = _activeUserId;
    if (uid != null) {
      _subscribeToNotifications(uid);
    }
  }

  /// تمييز إشعار كمقروء
  Future<void> markAsRead(String notificationId) async {
    try {
      await _service.markAsRead(notificationId);

      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1 && !_notifications[index].isRead) {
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
      final userId = _activeUserId;
      if (userId == null) return;

      await _service.markAllAsRead(userId);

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
      final wasUnread = _notifications.any((n) => n.id == notificationId && !n.isRead);

      await _service.deleteNotification(notificationId);

      _notifications.removeWhere((n) => n.id == notificationId);
      if (wasUnread && _unreadCount > 0) {
        _unreadCount--;
      }
      notifyListeners();

      AppLogger.d('✅ Notification deleted: $notificationId');
    } catch (e) {
      AppLogger.e('❌ Error deleting notification: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _stopListening();
    _authSubscription?.cancel();
    super.dispose();
  }
}
