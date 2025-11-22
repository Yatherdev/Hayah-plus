import 'package:flutter/material.dart';
import 'app_dialog.dart';
import '../../core/app_dialog_core.dart';

Future<DialogResult> showDeleteDialog(
    BuildContext context, {
      String title = 'تأكيد الحذف',
      String message = 'هل أنت متأكد أنك تريد حذف هذا العنصر؟',
    }) {
  return showAppDialog(
    context,
    config: const AppDialogConfig(
      variant: AppDialogVariant.destructive,
      title: 'تأكيد الحذف',
      message: 'هل أنت متأكد أنك تريد حذف هذا العنصر؟',
      icon: Icons.delete_forever_rounded,
      iconColor: Colors.red,
    ),
  );
}