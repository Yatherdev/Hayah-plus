import 'package:flutter/material.dart';
import 'app_dialog.dart';
import '../../core/app_dialog_core.dart';

Future<DialogResult> showExitDialog(
    BuildContext context, {
      String title = 'تأكيد الخروج',
      String message = 'هل أنت متأكد أنك تريد الخروج من التطبيق؟',
    }) {
  return showAppDialog(
    context,
    config: const AppDialogConfig(
      variant: AppDialogVariant.exit,
      title: 'تأكيد الخروج',
      message: 'هل أنت متأكد أنك تريد الخروج من التطبيق؟',
      icon: Icons.logout_rounded,
      iconColor: Colors.red,
    ),
  );
}