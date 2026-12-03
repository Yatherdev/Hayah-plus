import 'dart:core';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Dimensions {
  static double get spaceXXXXS => 2.h;
  static double get spaceXXXS => 4.h;
  static double get spaceXXS => 6.h;
  static double get spaceXS => 8.h;
  static double get spaceS => 12.h;
  static double get spaceM => 16.h;
  static double get spaceL => 24.h;
  static double get spaceXL => 32.h;
  static double get spaceXXL => 48.h;
  static double get spaceXXXL => 70.h;

  static double get screenPadding => 16.w;

  static double get fontTiny => 10.sp;
  static double get fontSmall => 12.sp;
  static double get fontRegular => 14.sp;
  static double get fontMedium => 16.sp;
  static double get fontLarge => 18.sp;
  static double get fontExtraLarge => 20.sp;
  static double get fontTitle => 24.sp;
  static double get fontBigTitle => 28.sp;
  static double get fontHero => 32.sp;

  static double get iconSizeXS => 14.w;
  static double get iconXS => 16.w;
  static double get iconS => 20.w;
  static double get iconM => 24.w;
  static double get iconL => 32.w;
  static double get iconXL => 40.w;

  static double get containerXS => 60.w;
  static double get containerS => 100.w;
  static double get containerSS => 125.w;
  static double get containerM => 150.w;
  static double get containerL => 200.w;
  static double get containerXL => 300.w;
  static double get containerXXL => 360.w;
  static double get containerDrawer => 240.w;

  static double get cardPaddingL => 12.0;

  static double get cardElevation => 4;
  static double get cardRadius => 12.r;
  static double get cardPadding => 6.w;
  static double get cardHeight => 40.h;
  static double get innerCardHeight => 40.h;
  static double get cardH40 => 40.h;
  static double get cardH50 => 50.h;
  static double get cardH60 => 60.h;

  static double get imageProfile => 80.w;
  static double get imageThumbnail => 60.w;
  static double get imageBannerHeight => 180.h;

  static double get buttonHeight => 55.h;
  static double get buttonWidth => 200.w;
  static double get buttonRadius => 12.r;
  static double get buttonPadding => 16.w;
  static double get buttonIconSize => 20.w;

  static double get radiusXS => 6.r;
  static double get radiusS => 8.r;
  static double get radiusM => 12.r;
  static double get radiusL => 16.r;
  static double get radiusXL => 24.r;

  static double get sizedBoxH4 => 4.h;
  static double get sizedBoxH8 => 8.h;
  static double get sizedBoxH16 => 16.h;
  static double get sizedBoxH24 => 24.h;
  static double get sizedBoxH32 => 32.h;
  static double get sizedBoxH55 => 60.h;

  static double get sizedBoxW4 => 4.w;
  static double get sizedBoxW8 => 8.w;
  static double get sizedBoxW16 => 16.w;
  static double get sizedBoxW24 => 24.w;
  static double get sizedBoxW32 => 32.w;

  static double get appBarHeight => 56.h;
  static double get appBarIconSize => 24.w;
  static double get appBarTitleSize => 20.sp;

  static double get textFieldHeight => 50.h;
  static double get textFieldRadius => 10.r;
  static double get textFieldPadding => 12.w;
  static double get textFieldFontSize => 14.sp;

  static double get bottomNavBarHeight => 60.h;
  static double get bottomNavBarIconSize => 24.w;
  static double get bottomNavBarFontSize => 12.sp;

  static BoxShadow get shadowLight => BoxShadow(
    color: Colors.black54,
    blurRadius: 6,
    offset: const Offset(0, 3),
  );

  static BoxShadow get shadowMedium => BoxShadow(
    color: Colors.black87,
    blurRadius: 10,
    offset: const Offset(0, 4),
  );

  static BoxShadow get shadowStrong => BoxShadow(
    color: Colors.black,
    blurRadius: 15,
    offset: const Offset(0, 5),
  );

  static double get containerHeightBloodItem => 40.h;
  static double get bloodCardWidth => 50.w;
  static double get bloodCardHeight => 40.h;

  static double get bloodCircleSize => 46.w;
  static double get actionButtonWidth => 40.w;
  static double get actionButtonHeight => 36.h;
  static double get listItemAnimOffsetY => .08;
  static Duration get listItemAnimDuration => const Duration(milliseconds: 320);
  static Duration get cardPressAnimDuration => const Duration(milliseconds: 120);
  static Duration get hoverAnimDuration => const Duration(milliseconds: 200);
  static double get cardBorderWidth => 1;
  static double get bloodCircleBorderWidth => 1.2;
  static double get actionButtonBorderWidth => 1.2;


  static Duration get fadeSlideDuration => const Duration(milliseconds: 320);
  static double   get listItemOffsetY   => .06;
  static BoxShadow get softCardShadow => BoxShadow(
    color: Colors.black.withValues(alpha: 0.05),
    blurRadius: 14, offset: const Offset(0, 6),
  );
  static double get btnHSmall => 36.h;
  static double get btnH      => 44.h;
}