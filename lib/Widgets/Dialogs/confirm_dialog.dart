import 'package:flutter/material.dart';
import 'app_dialog.dart';
import '../../core/app_dialog_core.dart';

Future<DialogResult> showConfirmDialog(
    BuildContext context, {
      String title = 'تأكيد',
      required String message,
      IconData icon = Icons.help_outline_rounded,
      Color? iconColor,
    }) {
  return showAppDialog(
    context,
    config: AppDialogConfig(
      variant: AppDialogVariant.confirm,
      title: title,
      message: message,
      icon: icon,
      iconColor: iconColor,
    ),
  );
}