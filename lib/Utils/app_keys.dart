import 'package:flutter/material.dart';

/// مفتاح الـ Navigator العام — في ملف منفصل عشان يتشارك
/// بين main.dart وخدمات الإشعارات بدون circular import
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
