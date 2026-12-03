import 'package:flutter/foundation.dart';

/// مسجل أحداث التطبيق
/// يستخدم للـ debugging و logging
class AppLogger {
  /// تسجيل معلومات عامة (Debug)
  static void d(Object? message) {
    if (!kReleaseMode) {
      // ignore: avoid_print
      print('📱 [DEBUG] $message');
    }
  }

  /// تسجيل أخطاء (Error)
  static void e(Object? message) {
    if (!kReleaseMode) {
      // ignore: avoid_print
      print('❌ [ERROR] $message');
    }
  }

  /// تسجيل تحذيرات (Warning)
  static void w(Object? message) {
    if (!kReleaseMode) {
      // ignore: avoid_print
      print('⚠️ [WARNING] $message');
    }
  }

  /// تسجيل معلومات (Info)
  static void i(Object? message) {
    if (!kReleaseMode) {
      // ignore: avoid_print
      print('ℹ️ [INFO] $message');
    }
  }
}


