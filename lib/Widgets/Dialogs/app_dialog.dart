import 'package:flutter/material.dart';

/// نتيجة موحّدة لكل الديالوجات
enum DialogResult { confirmed, cancelled, dismissed }

/// نوع الديالوج لسيناريوهات جاهزة
enum AppDialogVariant {
  custom,
  confirm,      // تأكيد عام
  destructive,  // حذف/خطر
  exit,         // تأكيد خروج
  success,      // شكراً/تم بنجاح
  failure,      // خطأ
  update,       // تحديث التطبيق
}

/// إعدادات زر داخل الديالوج
class AppDialogAction {
  final String label;
  final VoidCallback onTap;
  final Color? color;            // لون الخلفية
  final Color? foregroundColor;  // لون النص
  final bool isPrimary;          // لتمييز زر التأكيد

  const AppDialogAction({
    required this.label,
    required this.onTap,
    this.color,
    this.foregroundColor,
    this.isPrimary = false,
  });
}

/// الإعدادات العامة للديالوج
class AppDialogConfig {
  final AppDialogVariant variant;
  final String? title;
  final String? message;
  final Widget? customTitle;
  final Widget? customBody;
  final List<AppDialogAction>? actions;
  final bool barrierDismissible;
  final bool rtl;

  // عناصر بصرية اختيارية
  final IconData? icon;
  final Color? iconColor;
  final Widget? visual;

  const AppDialogConfig({
    this.variant = AppDialogVariant.custom,
    this.title,
    this.message,
    this.customTitle,
    this.customBody,
    this.actions,
    this.barrierDismissible = true,
    this.rtl = true,
    this.icon,
    this.iconColor,
    this.visual,
  });
}