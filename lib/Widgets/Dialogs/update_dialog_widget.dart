// lib/widgets/update_dialog.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:io' show Platform;
import '../../../../Model/app_version_model.dart';

class UpdateDialog extends StatelessWidget {
  final AppVersion newVersion;
  final bool isMandatory;

  const UpdateDialog({
    super.key,
    required this.newVersion,
    required this.isMandatory,
  });

  Future<void> _launchStore() async {
    const String packageName = "com.ahmedyatherdev.hayah";
    const String appStoreId = "123456789";

    Uri storeUrl;

    if (Platform.isIOS) {
      storeUrl = Uri.parse("https://apps.apple.com/app/id$appStoreId");
    } else {
      storeUrl = Uri.parse("https://play.google.com/store/apps/details?id=$packageName");
    }

    if (await canLaunchUrl(storeUrl)) {
      await launchUrl(storeUrl, mode: LaunchMode.externalApplication);
    } else {
      final Uri webUrl = Platform.isIOS
          ? Uri.parse("https://apps.apple.com/app/id$appStoreId")
          : Uri.parse("https://play.google.com/store/apps/details?id=$packageName");

      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !isMandatory,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // العنوان
                Center(
                  child: Text(
                    isMandatory ? 'تحديث ضروري 🔴' : 'تحديث جديد متاح 🟢',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),

                // المحتوى
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ما الجديد
                    Text(
                      'ما الجديد :',
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      newVersion.releaseNotes,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),

                    if (isMandatory) ...[
                      const SizedBox(height: 16),
                      // تحذير التحديث الإجباري
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red),
                        ),
                        child: Text(
                          'برجاء التحديث لاستمرار استخدام التطبيق',
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 24),

                // الأزرار
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // زر إلغاء (للتحديث الاختياري فقط)
                    if (!isMandatory)
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'لاحقاً',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),

                    // زر التحديث
                    TextButton(
                      onPressed: _launchStore,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isMandatory ? Colors.red.shade700 : Colors.green.shade700,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isMandatory ? 'تحديث الآن' : 'تحديث',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms).scale(delay: 100.ms, curve: Curves.easeOut),
        ),
      ),
    );
  }
}