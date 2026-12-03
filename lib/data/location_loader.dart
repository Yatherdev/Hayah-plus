import 'dart:convert';
import 'package:flutter/services.dart';
import '../Utils/app_logger.dart';

class LocationLoader {
  static Future<Map<String, dynamic>> loadLocationData() async {
    try {
      // ✅ المسار بالضبط زي pubspec.yaml
      final String response = await rootBundle.loadString('assets/data/governorates.json');
      if (response.isEmpty) {
        throw Exception('الملف فارغ');
      }
      final data = json.decode(response);
      return data as Map<String, dynamic>;  // ✅ يرجع الـ Map كامل (مع "المحافظات")
    } catch (e) {
      AppLogger.e('خطأ في تحميل الـ JSON: $e');
      rethrow;  // يرمي الخطأ للـ catch في UserDataScreen
    }
  }
}