import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'custom_color.dart';
import 'dimensions.dart';

class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: CustomColors.COLOR_PRIMARY,
      primary: CustomColors.COLOR_PRIMARY,
      secondary: CustomColors.COLOR_SECONDARY,
      background: CustomColors.COLOR_BACKGROUND,
      brightness: Brightness.light,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CustomColors.COLOR_BACKGROUND,
      useMaterial3: true,

      appBarTheme: AppBarTheme(
        backgroundColor: CustomColors.COLOR_PRIMARY,
        foregroundColor: CustomColors.COLOR_TEXT_PRIMARY,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: CustomColors.COLOR_TEXT_PRIMARY,
          fontSize: Dimensions.appBarTitleSize,
          fontWeight: FontWeight.w600,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),

      textTheme: TextTheme(
        titleLarge: TextStyle(
          fontSize: Dimensions.fontBigTitle,
          color: CustomColors.COLOR_TEXT_PRIMARY,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          fontSize: Dimensions.fontTitle,
          color: CustomColors.COLOR_TEXT_PRIMARY,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          fontSize: Dimensions.fontRegular,
          color: CustomColors.COLOR_TEXT_PRIMARY,
        ),
        bodyMedium: TextStyle(
          fontSize: Dimensions.fontSmall,
          color: CustomColors.COLOR_TEXT_SECONDARY,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        contentPadding: EdgeInsets.all(Dimensions.textFieldPadding),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
          borderSide: BorderSide(color: CustomColors.COLOR_DARK_GREY),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
          borderSide: BorderSide(color: CustomColors.COLOR_DARK_GREY),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
          borderSide: const BorderSide(color: CustomColors.COLOR_PRIMARY, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
          borderSide: const BorderSide(color: CustomColors.COLOR_ERROR),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CustomColors.COLOR_PRIMARY,
          foregroundColor: CustomColors.COLOR_WHITE,
          minimumSize: Size(Dimensions.buttonWidth, Dimensions.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
          ),
        ),
      ),

      dividerColor: CustomColors.COLOR_DIVIDER,
      iconTheme: IconThemeData(size: Dimensions.iconM, color: CustomColors.COLOR_DARK_GREY),
      cardTheme: CardThemeData(
        elevation: Dimensions.cardElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.cardRadius),
        ),
        margin: EdgeInsets.all(Dimensions.cardPadding),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: CustomColors.COLOR_WHITE,
        selectedItemColor: CustomColors.COLOR_NAVBAR_ACTIVE,
        unselectedItemColor: CustomColors.COLOR_NAVBAR_INACTIVE,
        selectedIconTheme: IconThemeData(size: Dimensions.bottomNavBarIconSize),
        unselectedIconTheme: IconThemeData(size: Dimensions.bottomNavBarIconSize),
        showUnselectedLabels: true,
        selectedLabelStyle: TextStyle(fontSize: Dimensions.bottomNavBarFontSize),
        unselectedLabelStyle: TextStyle(fontSize: Dimensions.bottomNavBarFontSize),
      ),
    );
  }
}


