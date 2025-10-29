import 'package:flutter/material.dart';
import '../../../Provider/profile_provider.dart';
import '../../../Utils/dimensions.dart';

/// API عام:
/// - LastDonateSheet.show(context, provider);
/// - LastDonateSheet.formatRelative(dateTime);
class LastDonateSheet {
  const LastDonateSheet._();

  static Future<void> show(
      BuildContext context,
      ProfileProvider provider,
      ) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent, // شفافية بسيطة برا الشيت
      isScrollControlled: true,
      builder: (_) {
        return Directionality( // مهم جداً للـ RTL
          textDirection: TextDirection.rtl,
          child: _RoundedSheetContainer(
            child: _LastDonateContent(provider: provider),
          ),
        );
      },
    );
  }

  static String formatRelative(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inDays < 1) return 'مؤخراً';

    if (diff.inDays < 30) {
      final days = diff.inDays;
      if (days == 1) return 'منذ يوم';
      if (days == 2) return 'منذ يومين';
      if (days <= 10) return 'منذ $days أيام';
      return 'منذ $days يوماً';
    }

    if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      if (months == 1) return 'منذ شهر';
      if (months == 2) return 'منذ شهرين';
      if (months <= 10) return 'منذ $months أشهر';
      return 'منذ $months شهراً';
    }

    final years = (diff.inDays / 365).floor();
    if (years == 1) return 'منذ سنة';
    if (years == 2) return 'منذ سنتين';
    return 'منذ $years سنوات';
  }
}

/// الـcontainer الخارجي اللي بيعمل شكل الشيت (radius + shadow)
class _RoundedSheetContainer extends StatelessWidget {
  final Widget child;
  const _RoundedSheetContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 20,
              offset: Offset(0, -8),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

/// المحتوى الأساسي للشيت
class _LastDonateContent extends StatelessWidget {
  final ProfileProvider provider;
  const _LastDonateContent({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.screenPadding,
        vertical: Dimensions.screenPadding,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SheetGrabber(),
            SizedBox(height: Dimensions.sizedBoxH16),

            _HeaderSection(onClose: () => Navigator.of(context).pop()),
            SizedBox(height: Dimensions.sizedBoxH24),

            // سيكشن: آخر تبرع قريب
            _SectionCard(
              title: 'آخر مرة تبرعت فيها',
              subtitle: 'اختيار سريع لو كنت متبرع مؤخراً',
              child: _RecentOptionsList(
                onSelectLabel: (label) {
                  _applyAndClose(context, provider, label);
                },
              ),
            ),

            SizedBox(height: Dimensions.sizedBoxH16),

            // سيكشن: بالشهور
            _SectionCard(
              title: 'الشهور الماضية',
              subtitle: 'قد إيه عدّى على آخر تبرع؟',
              child: _MonthsWrap(
                onSelectMonthsAgo: (monthsAgo) {
                  final now = DateTime.now();
                  final dt = DateTime(
                    now.year,
                    now.month - monthsAgo,
                    now.day,
                  );
                  final label = LastDonateSheet.formatRelative(dt);
                  _applyAndClose(context, provider, label);
                },
              ),
            ),

            SizedBox(height: Dimensions.sizedBoxH16),

            // سيكشن: بالسنين
            _SectionCard(
              title: 'السنوات الماضية',
              subtitle: 'لو آخر تبرع من فترة طويلة',
              child: _YearsWrap(
                onSelectYearsAgo: (yearsAgo) {
                  final now = DateTime.now();
                  final dt = DateTime(
                    now.year - yearsAgo,
                    now.month,
                    now.day,
                  );
                  final label = LastDonateSheet.formatRelative(dt);
                  _applyAndClose(context, provider, label);
                },
              ),
            ),

            SizedBox(height: Dimensions.sizedBoxH24),

            // زر اختيار تاريخ مخصص
            _CustomDateButton(
              onPickDate: () async {
                final picked = await _pickDate(context);
                if (picked != null) {
                  final label = LastDonateSheet.formatRelative(picked);
                  _applyAndClose(context, provider, label);
                }
              },
            ),

            SizedBox(height: Dimensions.sizedBoxH8),
          ],
        ),
      ),
    );
  }

  void _applyAndClose(
      BuildContext context,
      ProfileProvider provider,
      String value,
      ) {
    provider.controllers['lastDonate']?.text = value;
    provider.notifyListeners();
    Navigator.of(context).pop();
  }

  Future<DateTime?> _pickDate(BuildContext context) async {
    final now = DateTime.now();

    return showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (context, child) {
        // Theme مخصص للـ DatePicker بالأحمر
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.redAccent,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: ButtonStyle(
                foregroundColor: WidgetStatePropertyAll(Colors.redAccent),
              ),
            ),
          ),
          child: Directionality( // مهم كمان للـ picker نفسه
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        );
      },
    );
  }
}

/// الهاندل الصغير في أعلى الشيت
class _SheetGrabber extends StatelessWidget {
  const _SheetGrabber();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

/// الهيدر الأساسي: عنوان - وصف - زر X
class _HeaderSection extends StatelessWidget {
  final VoidCallback onClose;
  const _HeaderSection({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // زر إغلاق
        IconButton(
          onPressed: onClose,
          style: IconButton.styleFrom(
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: Icon(
            Icons.close_rounded,
            color: Colors.grey[600],
          ),
        ),

        const SizedBox(width: 8),

        // العنوان والنص
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تاريخ آخر تبرع',
                style: TextStyle(
                  fontSize: Dimensions.fontLarge,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'اختار أقرب وصف لتوقيت آخر تبرع ليك بالدم',
                style: TextStyle(
                  fontSize: Dimensions.fontSmall,
                  color: Colors.grey[600],
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// كارت سيكشن مع عنوان/وصف ومحتوى داخلي
class _SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(Dimensions.sizedBoxH16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // عنوان السيكشن
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: Dimensions.fontMedium,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: Dimensions.fontSmall,
                        color: Colors.grey[600],
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: Dimensions.sizedBoxH16),

          // المحتوى الحقيقي (أزرار/قائمة...)
          child,
        ],
      ),
    );
  }
}

/// الجزء الأول: اختيارات سريعة "مؤخراً، منذ أسبوع..."
class _RecentOptionsList extends StatelessWidget {
  final ValueChanged<String> onSelectLabel;
  const _RecentOptionsList({
    required this.onSelectLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SelectableTile(
          title: 'مؤخراً',
          icon: Icons.bolt_rounded,
          iconBg: Colors.red.shade50,
          onTap: () => onSelectLabel('مؤخراً'),
        ),
        _SelectableTile(
          title: 'منذ أسبوع',
          icon: Icons.calendar_today_rounded,
          iconBg: Colors.red.shade50,
          onTap: () => onSelectLabel('منذ أسبوع'),
        ),
        _SelectableTile(
          title: 'منذ أسبوعين',
          icon: Icons.event_note_rounded,
          iconBg: Colors.red.shade50,
          onTap: () => onSelectLabel('منذ أسبوعين'),
        ),
      ],
    );
  }
}

/// الجزء الثاني: الشهور اللي فاتت (Tags)
class _MonthsWrap extends StatelessWidget {
  final ValueChanged<int> onSelectMonthsAgo;
  const _MonthsWrap({
    required this.onSelectMonthsAgo,
  });

  String _labelFor(int n) {
    if (n == 1) return 'منذ شهر';
    if (n == 2) return 'منذ شهرين';
    return 'منذ $n أشهر';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Dimensions.sizedBoxW8,
      runSpacing: Dimensions.sizedBoxH8,
      children: List.generate(6, (i) {
        final n = i + 1;
        return _ChoiceChipButton(
          label: _labelFor(n),
          onTap: () => onSelectMonthsAgo(n),
        );
      }),
    );
  }
}

/// الجزء الثالث: السنين اللي فاتت (Tags)
class _YearsWrap extends StatelessWidget {
  final ValueChanged<int> onSelectYearsAgo;
  const _YearsWrap({
    required this.onSelectYearsAgo,
  });

  String _labelFor(int n) {
    if (n == 1) return 'منذ سنة';
    if (n == 2) return 'منذ سنتين';
    return 'منذ $n سنوات';
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Dimensions.sizedBoxW8,
      runSpacing: Dimensions.sizedBoxH8,
      children: List.generate(5, (i) {
        final n = i + 1;
        return _ChoiceChipButton(
          label: _labelFor(n),
          onTap: () => onSelectYearsAgo(n),
        );
      }),
    );
  }
}

/// زر Tag قابل للضغط (ستايل حد خفيف + خلفية فاتحة)
class _ChoiceChipButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ChoiceChipButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade300, width: 1),
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: Dimensions.fontSmall,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

/// عنصر صف قابل للضغط (ListTile ستايل مخصص)
class _SelectableTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconBg;
  final VoidCallback onTap;

  const _SelectableTile({
    required this.title,
    required this.icon,
    required this.iconBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusS),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: Dimensions.sizedBoxH16,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: Colors.redAccent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: Dimensions.fontMedium,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                    height: 1.2,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_left_rounded,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// الزر اللي تحت: اختيار تاريخ مخصص
class _CustomDateButton extends StatelessWidget {
  final Future<void> Function() onPickDate;
  const _CustomDateButton({required this.onPickDate});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPickDate,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: Dimensions.buttonHeight / 4,
            horizontal: Dimensions.buttonPadding,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
          ),
          elevation: 2,
          shadowColor: Colors.redAccent.withOpacity(.4),
        ),
        icon: const Icon(Icons.calendar_month_rounded),
        label: Text(
          'اختر تاريخ مخصص',
          style: TextStyle(
            fontSize: Dimensions.fontMedium,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}