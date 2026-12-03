import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../Widgets/Dialogs/app_dialog.dart';

class AppDialog extends StatelessWidget {
  final AppDialogConfig config;
  const AppDialog({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget? visual = config.visual;
    visual ??= (config.icon != null)
        ? CircleAvatar(
      radius: 28,
      backgroundColor: (config.iconColor ?? theme.primaryColor).withValues(alpha: .1),
      child: Icon(config.icon, color: config.iconColor ?? theme.primaryColor, size: 28),
    )
        : null;

    final titleWidget = config.customTitle ??
        (config.title != null
            ? Text(
          config.title!,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        )
            : const SizedBox.shrink());

    final bodyWidget = config.customBody ??
        (config.message != null
            ? Text(
          config.message!,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.5, fontSize: 15),
        )
            : const SizedBox.shrink());

    final actions = _buildActions(context, theme);

    final dialog = Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      backgroundColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.dialogBackgroundColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .13),
                blurRadius: 22,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (visual != null) ...[
                visual,
                const SizedBox(height: 12),
              ],
              Directionality(
                textDirection: config.rtl ? TextDirection.rtl : Directionality.of(context),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (config.title != null || config.customTitle != null) ...[
                      titleWidget,
                      const SizedBox(height: 12),
                    ],
                    if (config.message != null || config.customBody != null) ...[
                      bodyWidget,
                      const SizedBox(height: 20),
                    ],
                    actions,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 300.ms).scale(delay: 100.ms, curve: Curves.easeOut);

    return dialog;
  }

  Widget _buildActions(BuildContext context, ThemeData theme) {
    final actions = config.actions ?? _presetActions(context, theme);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: actions.map((a) {
        final bg = a.color ?? (a.isPrimary ? theme.primaryColor : Colors.grey.shade600);
        final fg = a.foregroundColor ?? Colors.white;
        return TextButton(
          onPressed: a.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
            child: Text(
              a.label,
              style: theme.textTheme.labelLarge?.copyWith(color: fg, fontWeight: FontWeight.w700),
            ),
          ),
        );
      }).toList(),
    );
  }

  List<AppDialogAction> _presetActions(BuildContext context, ThemeData theme) {
    switch (config.variant) {
      case AppDialogVariant.confirm:
        return [
          AppDialogAction(label: 'تأكيد', isPrimary: true, onTap: () => Navigator.of(context).pop(DialogResult.confirmed)),
          AppDialogAction(label: 'إلغاء', onTap: () => Navigator.of(context).pop(DialogResult.cancelled)),

        ];
      case AppDialogVariant.destructive:
        return [
          AppDialogAction(label: 'حذف', isPrimary: true, color: Colors.red, onTap: () => Navigator.of(context).pop(DialogResult.confirmed)),
          AppDialogAction(label: 'إلغاء', onTap: () => Navigator.of(context).pop(DialogResult.cancelled)),
        ];
      case AppDialogVariant.exit:
        return [
          AppDialogAction(label: 'خروج', isPrimary: true, color: Colors.red, onTap: () => Navigator.of(context).pop(DialogResult.confirmed)),
          AppDialogAction(label: 'إلغاء', onTap: () => Navigator.of(context).pop(DialogResult.cancelled)),
        ];
      case AppDialogVariant.success:
        return [
          AppDialogAction(label: 'تم', isPrimary: true, onTap: () => Navigator.of(context).pop(DialogResult.confirmed)),
        ];
      case AppDialogVariant.failure:
        return [
          AppDialogAction(label: 'حسناً', isPrimary: true, onTap: () => Navigator.of(context).pop(DialogResult.confirmed)),
        ];
      case AppDialogVariant.update:
        return [
          AppDialogAction(label: 'إغلاق', onTap: () => Navigator.of(context).pop(DialogResult.cancelled)),
        ];
      case AppDialogVariant.custom:
        return [
          AppDialogAction(label: 'إغلاق', onTap: () => Navigator.of(context).pop(DialogResult.cancelled)),
        ];
    }
  }
}

Future<DialogResult> showAppDialog(BuildContext context, {required AppDialogConfig config}) async {
  final res = await showDialog<DialogResult>(
    context: context,
    barrierDismissible: config.barrierDismissible,
    builder: (_) => AppDialog(config: config),
  );
  return res ?? DialogResult.dismissed;
}