import 'package:flutter/material.dart';

///====== ألوان الثيم الرئيسية (Theme Core) ======///
class CustomColors {
  /// اللون الرئيسي - (زر، عناصر بارزة)
  static const Color COLOR_PRIMARY = Color(0xFFCC0000);
  /// اللون الثانوي - (زر ثانوي، accent)
  static const Color COLOR_SECONDARY = Color(0xFFB22222);
  /// اللون الأسود والأبيض الرئيسيَين
  static const Color COLOR_WHITE = Color(0xFFFFFFFF);
  static const Color COLOR_BLACK = Color(0xFF000000);
  /// خلفية التطبيق (scaffold)
  static const Color COLOR_BACKGROUND = Color(0xFFF8F8F8);
  static const Color COLOR_SURFACE = Color(0xFFFFFFFF);
  /// ألوان شريط التطبيق السفلي
  static const Color COLOR_NAVBAR_ACTIVE = COLOR_PRIMARY;
  static const Color COLOR_NAVBAR_INACTIVE = Color(0xFF6B7280);
  /// شريط التطبيق العلوي (AppBar)
  static const Color COLOR_APPBAR_BG = COLOR_PRIMARY;
  static const Color COLOR_APPBAR_TITLE = COLOR_WHITE;

  // ====== ألوان النصوص والحدود الأساسية ====== //
  static const Color COLOR_TEXT_PRIMARY = Color(0xFF1F2937);
  static const Color COLOR_TEXT_SECONDARY = Color(0xFF6B7280);
  static const Color COLOR_DIVIDER = Color(0xFFE5E7EB);
  static const Color COLOR_BORDER = Color(0xFFE0E0E0);
  static const Color COLOR_LIGHT_GREY = Color(0xFFEEEEEE);
  static const Color COLOR_DARK_GREY = Color(0xFF333333);
  static const Color COLOR_SHADOW = Color(0x1A000000);

  // ====== ICONS_COLOR ====== //

  static const Color COLOR_CALL_ICON = Color(0xFF4CAF20);
  static const Color COLOR_DELETE_ICON = Color(0xFFCC2222);



  // ====== حالات (نجاح/تحذير/خطأ) ====== //
  static const Color COLOR_SUCCESS = Color(0xFF4CAF50);
  static const Color COLOR_WARNING = Color(0xFFFFC107);
  static const Color COLOR_ERROR = Color(0xFFE53935);
  static const Color COLOR_SUCCESS_LIGHT = Color(0xFFD1FAE5);
  static const Color COLOR_WARNING_LIGHT = Color(0xFFFEF3C7);
  static const Color COLOR_ERROR_LIGHT = Color(0xFFFEE2E2);

  // ====== ألوان حيادية وإضافية شائعة الاستخدام ====== //
  static const Color COLOR_NEUTRAL_LIGHT = Color(0xFFF3F4F6);

  // ====== تدرجات أساسية حسب الصفحة ====== //
  /// تدرج splash/الويدجت المهمة
  static const LinearGradient GRADIENT_SPLASH = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFEBEE),
      Color(0xFFFFCDD2),
      Color(0xFFEF9A9A),
      Color(0xFFCC0000),
    ],
    stops: [0.0, 0.3, 0.7, 1.0],
  );
  /// تدرج الدرج الجانبي
  static const LinearGradient GRADIENT_DRAWER = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [COLOR_SECONDARY, Color(0xFF8A0303)],
  );

  /// تدرج زر رئيسي إن لزم
  static const LinearGradient GRADIENT_BUTTON = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [COLOR_PRIMARY, COLOR_SECONDARY],
  );

  /// تدرج كارت أو هيدر إن وجد
  static const LinearGradient GRADIENT_CARD_HEADER = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [COLOR_NEUTRAL_LIGHT, COLOR_WHITE],
  );

  // ====== ألوان خاصة للتخصيص (مثلاً لـ Splash أو Drawer Widget) ====== //
  /// خلفية الدرج (Drawer)
  static const Color COLOR_DRAWER_BG = Color(0xFF8A0303);

  // ====== Deprecated/غير مستخدم حالياً ====== //
  /// أي لون غامض أو غير مؤكد الاستخدام يبقى هنا للفحص ثم الحذف
  static const Color COLOR_LEGACY_RED = Color(0xFFB22222); // احتمال حذف لاحقاً
}