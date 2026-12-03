import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Utils/app_logger.dart';

/// إرسال تقارير الأعطال لجدول app_errors في Supabase.
/// SELF-HOSTED بدل Crashlytics/Sentry — مفيش حسابات خارجية.
/// fire-and-forget: ميمنعش التطبيق أبداً، وفي throttle عشان
/// ما نغرقش الداتابيز لو حصل crash loop.
class CrashReportService {
  CrashReportService._();

  static final SupabaseClient _supabase = Supabase.instance.client;

  static String? _appVersion;
  static DateTime _lastReport = DateTime.fromMillisecondsSinceEpoch(0);
  static final Set<String> _recentMessages = {};
  static const _minInterval = Duration(seconds: 5);
  static const _maxRecent = 50;

  /// تسجيل أخطاء الـ zone اللي بتخرج بره FlutterError
  static void reportZoneError(Object error, StackTrace stack) {
    report(error.toString(), stack: stack.toString());
  }

  /// إرسال تقرير — آمن للاستدعاء من أي حتة، ومش بيستنى نتيجة
  static void report(String message, {String? stack}) {
    // قصّ الرسايل الطويلة عشان منخزنش حاجة ضخمة
    final trimmed = message.length > 4000
        ? '${message.substring(0, 4000)}…[truncated]'
        : message;

    // Throttle: رسالة واحدة كل 5 ثواني كحد أقصى + dedupe
    final now = DateTime.now();
    if (now.difference(_lastReport) < _minInterval) return;
    if (_recentMessages.contains(trimmed)) return;

    _lastReport = now;
    _recentMessages.add(trimmed);
    if (_recentMessages.length > _maxRecent) {
      _recentMessages.remove(_recentMessages.first);
    }

    unawaited(_send(trimmed, stack));
  }

  static Future<void> _send(String message, String? stack) async {
    try {
      _appVersion ??= await _loadVersion();

      await _supabase.from('app_errors').insert({
        'message': message,
        'stack': stack != null && stack.length > 8000
            ? '${stack.substring(0, 8000)}…[truncated]'
            : stack,
        'platform': defaultTargetPlatform.name,
        'app_version': _appVersion,
        'user_id': _supabase.auth.currentUser?.id,
      });
    } catch (e) {
      // لو الجدول مش موجود لسه أو مفيش نت — نسكت
      AppLogger.d('CrashReport: failed to send: $e');
    }
  }

  static Future<String> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    } catch (_) {
      return 'unknown';
    }
  }
}
