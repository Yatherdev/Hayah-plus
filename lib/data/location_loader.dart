import 'dart:convert';
import 'package:flutter/services.dart';

class LocationLoader {
  static Future<Map<String, dynamic>> loadLocationData() async {
    try {
      // ✅ المسار بالضبط زي pubspec.yaml
      final String response = await rootBundle.loadString('Assets/Data/governorates.json');
      if (response.isEmpty) {
        throw Exception('الملف فارغ');
      }
      final data = json.decode(response);
      return data as Map<String, dynamic>;  // ✅ يرجع الـ Map كامل (مع "المحافظات")
    } catch (e) {
      print('خطأ في تحميل الـ JSON: $e');  // ✅ للـ debug في console
      rethrow;  // يرمي الخطأ للـ catch في UserDataScreen
    }
  }
}