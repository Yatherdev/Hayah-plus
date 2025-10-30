import 'dart:core';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Dimensions {
  static double spaceXXXXS = 2.h;
  static double spaceXXXS = 4.h;
  static double spaceXXS = 6.h;
  static double spaceXS = 8.h;
  static double spaceS = 12.h;
  static double spaceM = 16.h;
  static double spaceL = 24.h;
  static double spaceXL = 32.h;
  static double spaceXXL = 48.h;
  static double spaceXXXL = 70.h;

  static double screenPadding = 16.w;

  static double fontTiny = 10.sp;
  static double fontSmall = 12.sp;
  static double fontRegular = 14.sp;
  static double fontMedium = 16.sp;
  static double fontLarge = 18.sp;
  static double fontExtraLarge = 20.sp;
  static double fontTitle = 24.sp;
  static double fontBigTitle = 28.sp;
  static double fontHero = 32.sp;

  static double iconSizeXS = 14.w;
  static double iconXS = 16.w;
  static double iconS = 20.w;
  static double iconM = 24.w;
  static double iconL = 32.w;
  static double iconXL = 40.w;

  static double containerXS = 60.w;
  static double containerS = 100.w;
  static double containerSS = 125.w;
  static double containerM = 150.w;
  static double containerL = 200.w;
  static double containerXL = 300.w;
  static double containerXXL = 360.w;
  static double containerDrawer = 240.w;

  static double cardElevation = 4;
  static double cardRadius = 12.r;
  static double cardPadding = 16.w;
  static double cardHeight = 40.h;
  static double innerCardHeight = 40.h;
  static double cardH40 = 40.h;
  static double cardH50 = 50.h;
  static double cardH60 = 60.h;

  static double imageProfile = 80.w;
  static double imageThumbnail = 60.w;
  static double imageBannerHeight = 180.h;

  static double buttonHeight = 48.h;
  static double buttonWidth = 200.w;
  static double buttonRadius = 12.r;
  static double buttonPadding = 16.w;
  static double buttonIconSize = 20.w;

  static double radiusXS = 6.r;
  static double radiusS = 8.r;
  static double radiusM = 12.r;
  static double radiusL = 16.r;
  static double radiusXL = 24.r;

  static double sizedBoxH4 = 4.h;
  static double sizedBoxH8 = 8.h;
  static double sizedBoxH16 = 16.h;
  static double sizedBoxH24 = 24.h;
  static double sizedBoxH32 = 32.h;
  static double sizedBoxH55 = 60.h;

  static double sizedBoxW4 = 4.w;
  static double sizedBoxW8 = 8.w;
  static double sizedBoxW16 = 16.w;
  static double sizedBoxW24 = 24.w;
  static double sizedBoxW32 = 32.w;

  static double appBarHeight = 56.h;
  static double appBarIconSize = 24.w;
  static double appBarTitleSize = 20.sp;

  static double textFieldHeight = 50.h;
  static double textFieldRadius = 10.r;
  static double textFieldPadding = 16.w;
  static double textFieldFontSize = 14.sp;

  static double bottomNavBarHeight = 60.h;
  static double bottomNavBarIconSize = 24.w;
  static double bottomNavBarFontSize = 12.sp;

  static const double cardPaddingg = 12.0;
  static const double radiusSS = 6.0;
  static const double radiusMM = 8.0;
  static const double radiusLL = 12.0;

  static BoxShadow shadowLight = BoxShadow(
    color: Colors.black54,
    blurRadius: 6,
    offset: const Offset(0, 3),
  );

  static BoxShadow shadowMedium = BoxShadow(
    color: Colors.black87,
    blurRadius: 10,
    offset: const Offset(0, 4),
  );

  static BoxShadow shadowStrong = BoxShadow(
    color: Colors.black,
    blurRadius: 15,
    offset: const Offset(0, 5),
  );

  static double containerHeightBloodItem = 40.h;
  static double bloodCardWidth = 50.w;
  static double bloodCardHeight = 40.h;

  static double bloodCircleSize = 46.w;
  static double actionButtonWidth = 40.w;
  static double actionButtonHeight = 36.h;
  static double listItemAnimOffsetY = .08;
  static Duration listItemAnimDuration = const Duration(milliseconds: 320);
  static Duration cardPressAnimDuration = const Duration(milliseconds: 120);
  static Duration hoverAnimDuration = const Duration(milliseconds: 200);
  static double cardBorderWidth = 1;
  static double bloodCircleBorderWidth = 1.2;
  static double actionButtonBorderWidth = 1.2;


  // إضافات اختيارية:
  static Duration fadeSlideDuration = const Duration(milliseconds: 320);
  static double   listItemOffsetY   = .06;
  static BoxShadow softCardShadow = BoxShadow(
    color: Colors.black.withOpacity(0.05),
    blurRadius: 14, offset: const Offset(0, 6),
  );
  static double btnHSmall = 36.h;
  static double btnH      = 44.h;
}