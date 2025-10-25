import 'package:flutter/material.dart';

void showLoadingDialog(BuildContext context, {String? message}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message ?? 'جاري التحميل...'),
        ],
      ),
    ),
  );
}

void hideLoadingDialog(BuildContext context) {
  if (Navigator.canPop(context)) Navigator.pop(context);
}