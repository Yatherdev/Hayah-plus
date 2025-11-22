import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'app_dialog.dart';
import '../../core/app_dialog_core.dart';

Future<DialogResult> showFailureDialog(
    BuildContext context, {
      String title = 'عذرًا، حدث خطأ',
      String message = 'يرجى المحاولة مرة أخرى وإدخال بيانات صحيحة',
      String lottieAsset = 'assets/animations/error.json',
    }) {
  return showAppDialog(
    context,
    config: AppDialogConfig(
      variant: AppDialogVariant.failure,
      title: title,
      message: message,
      visual: SizedBox(
        height: 80,
        width: 80,
        child: Lottie.asset(lottieAsset, fit: BoxFit.contain),
      ),
    ),
  );
}