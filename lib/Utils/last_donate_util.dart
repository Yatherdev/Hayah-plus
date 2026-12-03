class LastDonateUtil {
  LastDonateUtil._();

  static String? parseRelativeTextToIso(String text, {DateTime? now}) {
    now ??= DateTime.now();

    String t = text.replaceAll('أو أكثر', '').trim();

    bool hasNum = RegExp(r'[0-9]').hasMatch(t);
    int extractInt(String s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

    if (t == 'مؤخراً' || t == 'مؤخرًا' || t == 'اليوم') {
      return now.toIso8601String();
    }
    if (t == 'منذ أسبوع') {
      return now.subtract(const Duration(days: 7)).toIso8601String();
    }
    if (t == 'منذ أسبوعين') {
      return now.subtract(const Duration(days: 14)).toIso8601String();
    }
    if (t == 'منذ ٣ أسابيع' || t == 'منذ 3 أسابيع') {
      return now.subtract(const Duration(days: 21)).toIso8601String();
    }
    if (t == 'منذ شهر') {
      return DateTime(now.year, now.month - 1, now.day).toIso8601String();
    }
    if (t == 'منذ شهرين') {
      return DateTime(now.year, now.month - 2, now.day).toIso8601String();
    }
    if (t == 'منذ ٣ أشهر' || t == 'منذ 3 أشهر') {
      return DateTime(now.year, now.month - 3, now.day).toIso8601String();
    }
    if (t == 'منذ ٤ أشهر' || t == 'منذ 4 أشهر') {
      return DateTime(now.year, now.month - 4, now.day).toIso8601String();
    }
    if (t == 'منذ ٦ أشهر' || t == 'منذ 6 أشهر') {
      return DateTime(now.year, now.month - 6, now.day).toIso8601String();
    }
    if (t.startsWith('منذ سنة')) {
      return DateTime(now.year - 1, now.month, now.day).toIso8601String();
    }

    if (t.contains('أسبوع')) {
      final w = hasNum ? extractInt(t) : 1;
      return now.subtract(Duration(days: w * 7)).toIso8601String();
    }
    if (t.contains('يوم')) {
      final d = hasNum ? extractInt(t) : 1;
      return now.subtract(Duration(days: d)).toIso8601String();
    }
    if (t.contains('شهر')) {
      final m = hasNum ? extractInt(t) : 1;
      final dt = DateTime(now.year, now.month - m, now.day);
      return dt.toIso8601String();
    }
    if (t.contains('سنة') || t.contains('سنوات') || t.contains('سنتين')) {
      final y = hasNum ? extractInt(t) : (t.contains('سنتين') ? 2 : 1);
      final dt = DateTime(now.year - y, now.month, now.day);
      return dt.toIso8601String();
    }

    try {
      DateTime.parse(text);
      return text;
    } catch (_) {}

    return null;
  }

  static String formatRelativePrecise(DateTime dt, {DateTime? now}) {
    now ??= DateTime.now();
    final diff = now.difference(dt);
    final days = diff.inDays;

    if (days <= 0) {
      return 'اليوم';
    }

    if (days < 30) {
      if (days == 1) {
        return 'منذ يوم';
      }
      if (days == 2) {
        return 'منذ يومين';
      }
      if (days <= 10) {
        return 'منذ $days أيام';
      }
      return 'منذ $days يوم';
    }

    if (days < 365) {
      final months = (days / 30).floor();
      final remDays = days - (months * 30);

      String result;
      if (months == 1) {
        result = 'منذ شهر';
      } else if (months == 2) {
        result = 'منذ شهرين';
      } else {
        result = 'منذ $months شهور';
      }

      if (remDays >= 5) {
        result += ' و$remDays يوم';
      } else if (remDays == 1) {
        result += ' ويوم';
      } else if (remDays == 2) {
        result += ' ويومين';
      }

      return result;
    }

    final years = (days / 365).floor();
    final remDays = days - (years * 365);
    final remMonths = (remDays / 30).floor();
    final remExtraDays = remDays - (remMonths * 30);

    String result;
    if (years == 1) {
      result = 'منذ سنة';
    } else if (years == 2) {
      result = 'منذ سنتين';
    } else {
      result = 'منذ $years سنين';
    }

    if (remMonths > 0) {
      if (remMonths == 1) {
        result += ' و$remMonths شهر';
      } else if (remMonths == 2) {
        result += ' و$remMonths شهرين';
      } else {
        result += ' و$remMonths شهور';
      }
    } else if (remExtraDays > 0) {
      if (remExtraDays == 1) {
        result += ' ويوم';
      } else if (remExtraDays == 2) {
        result += ' ويومين';
      } else {
        result += ' و$remExtraDays يوم';
      }
    }

    return result;
  }
}
