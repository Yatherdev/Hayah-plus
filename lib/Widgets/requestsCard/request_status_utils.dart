import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Color statusColor(String status) {
  switch (status) {
    case 'accepted':
      return const Color(0xFF10B981); // Green
    case 'pending':
      return const Color(0xFFF59E0B); // Amber
    case 'rejected':
      return const Color(0xFFEF4444); // Red
    default:
      return const Color(0xFF6B7280); // Gray
  }
}

Color statusLightColor(String status) {
  switch (status) {
    case 'accepted':
      return const Color(0xFFD1FAE5);
    case 'pending':
      return const Color(0xFFFEF3C7);
    case 'rejected':
      return const Color(0xFFFEE2E2);
    default:
      return const Color(0xFFF3F4F6);
  }
}

String statusTextLabel(String status) {
  switch (status) {
    case 'accepted':
      return 'تم القبول';
    case 'pending':
      return 'قيد الانتظار';
    case 'rejected':
      return 'تم الرفض';
    default:
      return 'غير معروف';
  }
}

IconData statusIcon(String status) {
  switch (status) {
    case 'accepted':
      return Icons.check_circle;
    case 'pending':
      return Icons.access_time;
    case 'rejected':
      return Icons.cancel;
    default:
      return Icons.help;
  }
}

// ✅ دالة جديدة لتنسيق تاريخ آخر تبرع
String formatLastDonateDate(DateTime? date) {
  if (date == null) return 'لم يتبرع من قبل';

  final now = DateTime.now();
  final diff = now.difference(date);

  if (diff.inDays < 1) {
    return 'مؤخراً';
  } else if (diff.inDays < 30) {
    final days = diff.inDays;
    if (days == 1) return 'منذ يوم';
    if (days == 2) return 'منذ يومين';
    if (days >= 3 && days <= 10) return 'منذ $days أيام';
    return 'منذ $days يوماً';
  } else if (diff.inDays < 365) {
    final months = (diff.inDays / 30).floor();
    if (months == 1) return 'منذ شهر';
    if (months == 2) return 'منذ شهرين';
    if (months >= 3 && months <= 10) return 'منذ $months أشهر';
    return 'منذ $months شهراً';
  } else {
    final years = (diff.inDays / 365).floor();
    if (years == 1) return 'منذ سنة';
    if (years == 2) return 'منذ سنتين';
    return 'منذ $years سنوات';
  }
}

// ✅ دالة جديدة تعتمد على updated_at
String formatUpdatedTime(DateTime updatedAt) {
  final now = DateTime.now();
  final diff = now.difference(updatedAt);

  if (diff.inSeconds < 60) {
    return 'الآن';
  } else if (diff.inMinutes < 60) {
    final m = diff.inMinutes;
    if (m == 1) return 'منذ دقيقة';
    if (m == 2) return 'منذ دقيقتين';
    if (m >= 3 && m <= 10) return 'منذ $m دقائق';
    return 'منذ $m دقيقة';
  } else if (diff.inHours < 24) {
    final h = diff.inHours;
    if (h == 1) return 'منذ ساعة';
    if (h == 2) return 'منذ ساعتين';
    if (h >= 3 && h <= 10) return 'منذ $h ساعات';
    return 'منذ $h ساعة';
  } else if (diff.inDays < 7) {
    final d = diff.inDays;
    if (d == 1) return 'منذ يوم';
    if (d == 2) return 'منذ يومين';
    return 'منذ $d أيام';
  } else {
    final dateFormat = DateFormat('yyyy/MM/dd', 'ar');
    return dateFormat.format(updatedAt);
  }
}