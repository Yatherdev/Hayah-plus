import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hayah/Utils/dimensions.dart';
import 'package:hayah/Utils/last_donate_util.dart';

class LastDonateSheet {
  const LastDonateSheet._();

  static Future<String?> pick(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _StylishSheet(),
    );
  }

  // للإبقاء على توافق الخلفية إن احتجت
  static String formatRelative(DateTime dt) {
    return LastDonateUtil.formatRelativePrecise(dt);
  }
}

class _StylishSheet extends StatelessWidget {
  const _StylishSheet();

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .95),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                Dimensions.screenPadding,
                Dimensions.sizedBoxH16,
                Dimensions.screenPadding,
                MediaQuery.of(context).viewInsets.bottom + Dimensions.sizedBoxH16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  _Handle(),
                  SizedBox(height: 10),
                  _Header(),
                  SizedBox(height: 16),
                  _OptionsGrid(),
                  SizedBox(height: 12),
                  _AnimatedDatePickerButton(),
                  SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.water_drop_rounded, color: Colors.redAccent, size: 34),
        const SizedBox(height: 6),
        Text(
          "متى كانت آخر مرة تبرعت فيها؟",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: Dimensions.fontLarge,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "اختر أقرب وصف يناسب حالتك",
          style: TextStyle(
            fontSize: Dimensions.fontSmall,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

class _OptionsGrid extends StatelessWidget {
  const _OptionsGrid();

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> options = [
      {"label": "اليوم", "icon": Icons.flash_on_rounded},
      {"label": "منذ أسبوع", "icon": Icons.calendar_today_rounded},
      {"label": "منذ أسبوعين", "icon": Icons.event_note_rounded},
      {"label": "منذ ٣ أسابيع", "icon": Icons.date_range_rounded},
      {"label": "منذ شهر", "icon": Icons.schedule_rounded},
      {"label": "منذ شهرين", "icon": Icons.timelapse_rounded},
      {"label": "منذ ٣ أشهر", "icon": Icons.timeline_rounded},
      {"label": "منذ ٤ أشهر", "icon": Icons.timeline_rounded},
      {"label": "منذ ٦ أشهر", "icon": Icons.timeline_rounded},
      {"label": "منذ سنة أو أكثر", "icon": Icons.history_rounded},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 3.0,
      ),
      itemCount: options.length,
      itemBuilder: (context, i) {
        final opt = options[i];
        return _OptionCard(
          label: opt["label"],
          icon: opt["icon"],
          onTap: () => Navigator.of(context).pop(opt["label"]), // نرجّع النص، والتحويل يحصل وقت الحفظ
        );
      },
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _OptionCard({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.redAccent.withValues(alpha: .2)),
          boxShadow: [
            BoxShadow(
              color: Colors.redAccent.withValues(alpha: .06),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.redAccent, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: Dimensions.fontMedium,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedDatePickerButton extends StatefulWidget {
  const _AnimatedDatePickerButton();

  @override
  State<_AnimatedDatePickerButton> createState() => _AnimatedDatePickerButtonState();
}

class _AnimatedDatePickerButtonState extends State<_AnimatedDatePickerButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: now,
            firstDate: DateTime(1900),
            lastDate: now,
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: Colors.redAccent,
                    onPrimary: Colors.white,
                    onSurface: Colors.black,
                  ),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                ),
              );
            },
          );
          if (picked != null && context.mounted) {
            // نرجّع نص نسبي واضح
            Navigator.of(context).pop(LastDonateUtil.formatRelativePrecise(picked));
          }
        },
        child: Container(
          width: double.infinity,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.redAccent.withValues(alpha: .25),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_month_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text(
                "اختر تاريخ مخصص",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}