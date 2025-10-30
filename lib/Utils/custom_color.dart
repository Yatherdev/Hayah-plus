import 'package:flutter/material.dart';

class CustomColors {
  // ألوانك الأصلية
  static const Color white = Color(0xFFFFFFFF);
  static const Color oxygenated = Color(0xFFFF4C4C);
  static const Color red1 = Color(0xFFFEE2E2);
  static const Color red2 = Color(0xFFFEC1C1);
  static const Color red3 = Color(0xFFFFA1A1);
  static const Color arterial = Color(0xFFB22222);
  static const Color venous = Color(0xFF8A0303);
  static const Color clotted = Color(0xFF5C0000);
  static const Color dried = Color(0xFF3B0A0A);

  static const Color mediumRed = Color(0xFFCC0000);
  static const Color darkRed = Color(0xFF990000);
  static const Color maroon = Color(0xFF800000);

  static const LinearGradient linearGradient = LinearGradient(
    colors: [oxygenated, arterial, venous, clotted, dried],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const RadialGradient radialGradient = RadialGradient(
    colors: [oxygenated, arterial, venous, clotted, dried],
    center: Alignment.center, radius: .8,
  );
  static const LinearGradient softRedGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B6B), Color(0xFFE63946)],
  );
  static const LinearGradient darkRedGradient = LinearGradient(
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
    colors: [Color(0xFFB22222), Color(0xFF8A0303)],
  );
  static const LinearGradient bloodCardGradient = LinearGradient(
    colors: [oxygenated, arterial, venous],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  // عامة
  static const Color background = Color(0xFFF8F8F8);
  static const Color lightGrey  = Color(0xFFEEEEEE);
  static const Color darkGrey   = Color(0xFF333333);
  static const Color shadow     = Color(0x1A000000);

  // حالات
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color error   = Color(0xFFE53935);

  // إضافات منظمة للاستخدام في النصوص/الهيدر/الحدود
  static const Color textPrimary   = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color divider       = Color(0xFFE5E7EB);

  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color errorLight   = Color(0xFFFEE2E2);
  static const Color neutralLight = Color(0xFFF3F4F6);

  static const LinearGradient cardHeaderGradient = LinearGradient(
    begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [neutralLight, white],
  );
}