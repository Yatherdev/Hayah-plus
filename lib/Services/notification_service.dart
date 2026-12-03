import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:workmanager/workmanager.dart'; // TODO: تعطيل مؤقتاً بسبب مشاكل التوافق
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/requests_model.dart';
import '../Utils/app_logger.dart';
import 'notifications_db_service.dart';

/// خدمة الإشعارات المحلية
/// تعمل مع جميع نسخ Android و iOS بشكل سلس
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final NotificationsDbService _dbService = NotificationsDbService();
  bool _initialized = false;
  Timer? _foregroundSyncTimer;
  static const String _channelIdDonations = 'donation_requests_channel';
  static const String _channelIdUpdates = 'donation_updates_channel';
  static const String _channelNameDonations = 'طلبات التبرع';
  static const String _channelNameUpdates = 'تحديثات التبرع';

  /// دالة callback للـ background tasks
  @pragma('vm:entry-point')
  static void callbackDispatcher() {
    // TODO: تعطيل workmanager مؤقتاً
    // Workmanager().executeTask((task, inputData) async {
    //   try {
    //     AppLogger.d('🔔 Background task started: $task');
    //     final notificationService = NotificationService();
    //     await notificationService._checkForNewRequests();
    //     AppLogger.d('✅ Background task completed successfully');
    //     return Future.value(true);
    //   } catch (e) {
    //     AppLogger.e('❌ Background task error: $e');
    //     return Future.value(false);
    //   }
    // });
  }

  /// تهيئة خدمة الإشعارات
  Future<void> initialize() async {
    if (_initialized) {
      AppLogger.d('⚠️ NotificationService already initialized');
      return;
    }

    try {
      AppLogger.d('🚀 Initializing NotificationService...');

      // إعدادات Android
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // إعدادات iOS
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // تهيئة الإشعارات
      final initialized = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      if (initialized != true) {
        AppLogger.e('❌ Failed to initialize notifications');
        return;
      }

      AppLogger.d('✅ Notifications initialized');

      // إنشاء قنوات الإشعارات (Android)
      await _createNotificationChannels();

      // طلب الأذونات
      await _requestPermissions();

      // تهيئة Workmanager للـ background tasks
      await _initializeWorkmanager();

      _initialized = true;
      AppLogger.d('✅ NotificationService initialized successfully');
    } catch (e) {
      AppLogger.e('❌ Error initializing NotificationService: $e');
      _initialized = false;
    }
  }

  /// إنشاء قنوات الإشعارات (Android 8.0+)
  Future<void> _createNotificationChannels() async {
    if (!Platform.isAndroid) return;

    try {
      final androidImplementation = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation == null) return;

      // قناة طلبات التبرع
      const donationChannel = AndroidNotificationChannel(
        _channelIdDonations,
        _channelNameDonations,
        description: 'إشعارات طلبات التبرع الجديدة',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
        showBadge: true,
      );

      await androidImplementation.createNotificationChannel(donationChannel);
      AppLogger.d('✅ Created donation channel');

      // قناة تحديثات التبرع
      const updateChannel = AndroidNotificationChannel(
        _channelIdUpdates,
        _channelNameUpdates,
        description: 'إشعارات تحديثات طلبات التبرع',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
        showBadge: true,
      );

      await androidImplementation.createNotificationChannel(updateChannel);
      AppLogger.d('✅ Created update channel');
    } catch (e) {
      AppLogger.e('❌ Error creating notification channels: $e');
    }
  }

  /// طلب أذونات الإشعارات
  Future<void> _requestPermissions() async {
    try {
      // Android 13+ (API 33+) يحتاج POST_NOTIFICATIONS permission
      if (Platform.isAndroid) {
        final androidImplementation = _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

        if (androidImplementation != null) {
          final granted = await androidImplementation.requestNotificationsPermission();
          if (granted == true) {
            AppLogger.d('✅ Android notification permission granted');
          } else {
            AppLogger.w('⚠️ Android notification permission denied');
          }
        }
      }

      // iOS permissions
      if (Platform.isIOS) {
        final iosImplementation = _notifications.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

        if (iosImplementation != null) {
          final granted = await iosImplementation.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
          if (granted == true) {
            AppLogger.d('✅ iOS notification permission granted');
          } else {
            AppLogger.w('⚠️ iOS notification permission denied');
          }
        }
      }
    } catch (e) {
      AppLogger.e('❌ Error requesting permissions: $e');
    }
  }

  /// تهيئة Workmanager للـ background tasks
  Future<void> _initializeWorkmanager() async {
    try {
      // TODO: تعطيل workmanager مؤقتاً بسبب مشاكل التوافق
      // سيتم تفعيله لاحقاً بعد تحديث workmanager
      AppLogger.d('⚠️ Workmanager temporarily disabled due to compatibility issues');
      
      // await Workmanager().initialize(
      //   callbackDispatcher,
      //   isInDebugMode: false,
      // );

      // // إلغاء أي مهام سابقة ثم تسجيل المهمة الجديدة
      // await Workmanager().cancelByUniqueName("check-new-requests");

      // // تسجيل مهمة دورية كل 15 دقيقة
      // await Workmanager().registerPeriodicTask(
      //   "check-new-requests",
      //   "checkNewRequests",
      //   frequency: const Duration(minutes: 15),
      //   constraints: Constraints(
      //     networkType: NetworkType.connected,
      //     requiresBatteryNotLow: false,
      //     requiresCharging: false,
      //     requiresDeviceIdle: false,
      //     requiresStorageNotLow: false,
      //   ),
      //   existingWorkPolicy: ExistingWorkPolicy.replace,
      // );

      // AppLogger.d('✅ Workmanager initialized and task registered');
    } catch (e) {
      AppLogger.e('❌ Error initializing Workmanager: $e');
    }
  }

  /// معالج الضغط على الإشعار
  void _onNotificationTapped(NotificationResponse response) {
    AppLogger.d('🔔 Notification tapped: ${response.payload}');
    // يمكن إضافة navigation logic هنا لاحقاً
  }

  /// مزامنة الإشعارات عند فتح التطبيق أو تسجيل الدخول أو العودة للواجهة.
  Future<void> syncNow() => _checkForNewRequests();

  /// تحديث دوري أثناء بقاء التطبيق مفتوحًا. Workmanager غير مضاف للمشروع.
  void startForegroundSync() {
    _foregroundSyncTimer?.cancel();
    _foregroundSyncTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      syncNow();
    });
  }

  void stopForegroundSync() {
    _foregroundSyncTimer?.cancel();
    _foregroundSyncTimer = null;
  }

  /// فحص الطلبات الجديدة (يتم استدعاؤها في الخلفية)
  Future<void> _checkForNewRequests() async {
    try {
      AppLogger.d('🔍 Checking for new requests...');

      final supabase = Supabase.instance.client;
      final currentUser = supabase.auth.currentUser;

      if (currentUser == null) {
        AppLogger.d('⚠️ No user logged in, skipping check');
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final notificationsEnabled = prefs.getBool('notifications_enabled') ?? false;

      if (!notificationsEnabled) {
        AppLogger.d('⚠️ Notifications disabled by user');
        return;
      }

      final lastCheckTime = prefs.getString('last_notification_check');
      final now = DateTime.now();

      // أول تشغيل: نسجّل الوقت الحالي كخط أساس بدون إشعارات،
      // عشان منبعتش إشعارات لطلبات قديمة موجودة قبل تفعيل الإشعارات
      if (lastCheckTime == null) {
        await prefs.setString('last_notification_check', now.toIso8601String());
        AppLogger.d('✅ First run — baseline recorded, no notifications sent');
        return;
      }

      // جلب فصيلة دم المستخدم
      final userResponse = await supabase
          .from('users')
          .select('blood_type')
          .eq('id', currentUser.id)
          .maybeSingle();

      if (userResponse == null) {
        AppLogger.d('⚠️ User not found in database');
        return;
      }

      // فحص الطلبات الموجهة لهذا الحساب. الفصيلة مش شرطًا تطابق فصيلة المتبرع.
      var donorQuery = supabase
          .from('requests')
          .select()
          .eq('to_uid', currentUser.id)
          .eq('status', 'pending')
          .gt('timestamp', lastCheckTime);

      final donorRequests = await donorQuery
          .order('timestamp', ascending: false)
          .limit(10);

      if (donorRequests.isNotEmpty) {
        AppLogger.d('📬 Found ${donorRequests.length} new donor requests');
        for (var requestData in donorRequests) {
          try {
            final request = RequestModel.fromMap(requestData);
            await _showDonorNotification(request);
            // تأخير صغير بين الإشعارات
            await Future.delayed(const Duration(milliseconds: 500));
          } catch (e) {
            AppLogger.e('❌ Error showing donor notification: $e');
          }
        }
      }

      // فحص المتبرعين الذين قبلوا الطلبات (للمستخدم الذي أنشأ الطلب)
      final requesterQuery = supabase
          .from('requests')
          .select()
          .eq('from_uid', currentUser.id)
          .eq('status', 'accepted')
          .gt('updated_at', lastCheckTime);

      final requesterRequests = await requesterQuery
          .order('updated_at', ascending: false)
          .limit(10);

      if (requesterRequests.isNotEmpty) {
        AppLogger.d('📬 Found ${requesterRequests.length} new accepted requests');
        for (var requestData in requesterRequests) {
          try {
            final request = RequestModel.fromMap(requestData);
            await _showRequesterNotification(
              request,
              remainingBags: request.remainingBags,
            );
            await Future.delayed(const Duration(milliseconds: 500));
          } catch (e) {
            AppLogger.e('❌ Error showing requester notification: $e');
          }
        }
      }

      // تحديث وقت آخر فحص
      await prefs.setString('last_notification_check', now.toIso8601String());
      AppLogger.d('✅ Check completed successfully');
    } catch (e) {
      AppLogger.e('❌ Error checking for new requests: $e');
    }
  }

  /// عرض إشعار للمتبرع (طلب جديد)
  Future<void> _showDonorNotification(RequestModel request) async {
    try {
      final patientInfo = request.patientName != null 
          ? '${request.patientName} في ${request.hospitalName ?? ""} محتاج ${request.bagsCount} أكياس'
          : '${request.fromName} في ${request.fromGovernorate} محتاج ${request.bloodType}';

      final androidDetails = AndroidNotificationDetails(
        _channelIdDonations,
        _channelNameDonations,
        channelDescription: 'إشعارات طلبات التبرع الجديدة',
        importance: Importance.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        ticker: 'طلب تبرع جديد',
        styleInformation: BigTextStyleInformation(
          patientInfo,
          contentTitle: 'طلب تبرع جديد',
          summaryText: patientInfo,
        ),
        icon: '@mipmap/ic_launcher',
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        autoCancel: true,
        ongoing: false,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        request.id.hashCode.abs(),
        'طلب تبرع جديد',
        patientInfo,
        details,
        payload: 'request_${request.id}',
      );

      // حفظ الإشعار في قاعدة البيانات
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser != null) {
        await _dbService.saveNotification(
          userId: request.toUid,
          title: 'طلب تبرع جديد',
          body: patientInfo,
          type: 'donation_request',
          requestId: request.id,
          payload: 'request_${request.id}',
        );
      }

      AppLogger.d('✅ Donor notification shown: ${request.id}');
    } catch (e) {
      AppLogger.e('❌ Error showing donor notification: $e');
    }
  }

  /// عرض إشعار لمُنشئ الطلب (متبرع قبل الطلب)
  Future<void> _showRequesterNotification(RequestModel request, {required int remainingBags}) async {
    try {
      final messageText = 'المتبقي $remainingBags أكياس فقط';
      final androidDetails = AndroidNotificationDetails(
        _channelIdUpdates,
        _channelNameUpdates,
        channelDescription: 'إشعارات تحديثات طلبات التبرع',
        importance: Importance.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        ticker: 'متبرع جديد!',
        styleInformation: BigTextStyleInformation(
          messageText,
          contentTitle: 'متبرع جديد!',
          summaryText: messageText,
        ),
        icon: '@mipmap/ic_launcher',
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        autoCancel: true,
        ongoing: false,
      );

      final iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        'requester_${request.id}'.hashCode.abs(),
        'متبرع جديد!',
        messageText,
        details,
        payload: 'requester_${request.id}',
      );

      // حفظ الإشعار في قاعدة البيانات
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser != null) {
        await _dbService.saveNotification(
          userId: request.fromUid,
          title: 'متبرع جديد!',
          body: messageText,
          type: 'donation_accepted',
          requestId: request.id,
          payload: 'requester_${request.id}',
        );
      }

      AppLogger.d('✅ Requester notification shown: ${request.id}');
    } catch (e) {
      AppLogger.e('❌ Error showing requester notification: $e');
    }
  }

  /// عرض ديالوج طلب إذن الإشعارات
  static Future<bool> showPermissionDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.notifications_active, color: Colors.red),
              SizedBox(width: 8),
              Text('تفعيل الإشعارات'),
            ],
          ),
          content: const Text(
            'عايزين نبلغك لو فيه طلب تبرع جديد، موافق تفعل الإشعارات؟',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'لأ خلاص',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('موافق'),
            ),
          ],
        ),
      ),
    ) ?? false;
  }

  /// إلغاء جميع الإشعارات
  Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
      AppLogger.d('✅ All notifications cancelled');
    } catch (e) {
      AppLogger.e('❌ Error cancelling notifications: $e');
    }
  }

  /// التحقق من حالة التهيئة
  bool get isInitialized => _initialized;

  /// فحص الأذونات (للتحقق البرمجي)
  Future<bool> checkPermission() async {
    if (!Platform.isAndroid) return true;

    try {
      final androidImplementation = _notifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation == null) return false;

      final granted = await androidImplementation.areNotificationsEnabled();
      return granted ?? false;
    } catch (e) {
      AppLogger.e('❌ Error checking permission: $e');
      return false;
    }
  }
}
