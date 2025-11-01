import 'package:flutter/foundation.dart';

class AppLogger {
  static void d(Object? message) {
    if (!kReleaseMode) {
      // ignore: avoid_print
      print(message);
    }
  }

  static void e(Object? message) {
    if (!kReleaseMode) {
      // ignore: avoid_print
      print(message);
    }
  }
}


