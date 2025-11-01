import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

enum AppTransition {
  slideUp,      // من أسفل لأعلى + خفة خفيفة
  slideRight,   // من يمين لليسار (RTL-friendly)
  fade,         // تلاشي نظيف
  scaleFade,    // تكبير خفيف مع تلاشي
  cupertino,    // ستايل iOS
}

Route<T> appPageRoute<T>(
    Widget page, {
      AppTransition transition = AppTransition.slideUp,
      Duration duration = const Duration(milliseconds: 350),
      Curve curve = Curves.fastOutSlowIn,
    }) {
  switch (transition) {
    case AppTransition.cupertino:
      return CupertinoPageRoute<T>(builder: (_) => page);

    default:
      return PageRouteBuilder<T>(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, secondary, child) {
          final curved = CurvedAnimation(parent: animation, curve: curve);
          switch (transition) {
            case AppTransition.slideUp:
              final offset = Tween<Offset>(
                begin: const Offset(0, .08),
                end: Offset.zero,
              ).animate(curved);
              final fade = Tween<double>(begin: .0, end: 1).animate(curved);
              return FadeTransition(
                opacity: fade,
                child: SlideTransition(position: offset, child: child),
              );

            case AppTransition.slideRight:
              final offset = Tween<Offset>(
                begin: const Offset(0.15, 0),
                end: Offset.zero,
              ).animate(curved);
              final fade = Tween<double>(begin: .0, end: 1).animate(curved);
              return FadeTransition(
                opacity: fade,
                child: SlideTransition(position: offset, child: child),
              );

            case AppTransition.scaleFade:
              final scale = Tween<double>(begin: .98, end: 1).animate(curved);
              final fade = Tween<double>(begin: .0, end: 1).animate(curved);
              return FadeTransition(
                opacity: fade,
                child: ScaleTransition(scale: scale, child: child),
              );

            case AppTransition.fade:
              return FadeTransition(opacity: curved, child: child);

            case AppTransition.cupertino:
            // غطّيناه فوق
              return child;
          }
        },
      );
  }
}