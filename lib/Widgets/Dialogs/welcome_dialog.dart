import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'app_dialog.dart';
import '../../core/app_dialog_core.dart';

Future<DialogResult> showThanksDialog(
    BuildContext context, {
      String title = 'شكراً لإختيارك أن تكون من عائلتنا المميّزة',
      String message = 'بقلوب ممتنّة ونبضات فرح، نرحّب بك في منصّة حيات+.',
      String lottieAsset = 'assets/animations/check_success.json',
    }) {
  return showAppDialog(
    context,
    config: AppDialogConfig(
      variant: AppDialogVariant.success,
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