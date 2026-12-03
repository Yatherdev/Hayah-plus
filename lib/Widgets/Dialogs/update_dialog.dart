import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;
import 'app_dialog.dart';
import '../../core/app_dialog_core.dart';

Future<DialogResult> showUpdateDialog(
    BuildContext context, {
      required String releaseNotes,
      bool isMandatory = false,
      String? androidPackageId,
      String? iosAppId,
    }) async {
  final String androidUrl = androidPackageId != null
      ? 'https://play.google.com/store/apps/details?id=$androidPackageId'
      : 'https://play.google.com/store';
  final String iosUrl = iosAppId != null
      ? 'https://apps.apple.com/app/id$iosAppId'
      : 'https://apps.apple.com';

  final String storeUrl = Platform.isIOS ? iosUrl : androidUrl;

  return showAppDialog(
    context,
    config: AppDialogConfig(
      variant: AppDialogVariant.update,
      title: isMandatory ? 'تحديث ضروري 🔴' : 'تحديث جديد متاح 🟢',
      message: 'ما الجديد:\n$releaseNotes',
      barrierDismissible: !isMandatory,
      actions: [
        if (!isMandatory)
          AppDialogAction(
            label: 'لاحقاً',
            onTap: () => Navigator.of(context).pop(DialogResult.cancelled),
          ),
        AppDialogAction(
          label: isMandatory ? 'تحديث الآن' : 'تحديث',
          isPrimary: true,
          color: isMandatory ? Colors.red.shade700 : Colors.green.shade700,
          onTap: () async {
            final navigator = Navigator.of(context);
            final uri = Uri.parse(storeUrl);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
            navigator.pop(DialogResult.confirmed);
          },
        ),
      ],
    ),
  );
}