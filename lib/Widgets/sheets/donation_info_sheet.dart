import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Utils/dimensions.dart';
import '../../Utils/custom_color.dart';
import '../../Widgets/custom_button.dart';

class DonationInfoSheet {
  const DonationInfoSheet._();

  static Future<bool?> show(
    BuildContext context, {
    required String patientName,
    required String hospitalName,
    required int requiredBags,
    int? remainingBags,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => _DonationInfoSheetContent(
        patientName: patientName,
        hospitalName: hospitalName,
        requiredBags: requiredBags,
        remainingBags: remainingBags ?? requiredBags,
      ),
    );
  }
}

class _DonationInfoSheetContent extends StatefulWidget {
  final String patientName;
  final String hospitalName;
  final int requiredBags;
  final int remainingBags;

  const _DonationInfoSheetContent({
    required this.patientName,
    required this.hospitalName,
    required this.requiredBags,
    required this.remainingBags,
  });

  @override
  State<_DonationInfoSheetContent> createState() => _DonationInfoSheetContentState();
}

class _DonationInfoSheetContentState extends State<_DonationInfoSheetContent> {
  void _callHotline() async {
    final uri = Uri.parse('tel:137');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر بدء المكالمة')),
        );
      }
    }
  }

  void _copyPatientInfo() {
    final text = 'تبرع موجه للمريض: ${widget.patientName}\nمستشفى: ${widget.hospitalName}';
    Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم نسخ المعلومات')),
      );
    }
  }

  void _confirmDonation() {
    Navigator.of(context).pop(true);
  }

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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Handle(),
                    SizedBox(height: Dimensions.sizedBoxH16),
                    // اسم المريض كبير
                    Text(
                      widget.patientName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Dimensions.fontTitle,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: Dimensions.sizedBoxH16),
                    // المستشفى
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.local_hospital, color: CustomColors.COLOR_PRIMARY, size: Dimensions.iconM),
                        SizedBox(width: Dimensions.spaceS),
                        Text(
                          widget.hospitalName,
                          style: TextStyle(
                            fontSize: Dimensions.fontLarge,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Dimensions.sizedBoxH16),
                    // عدد الأكياس
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'عدد الأكياس المطلوبة: ',
                          style: TextStyle(
                            fontSize: Dimensions.fontRegular,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          '${widget.requiredBags}',
                          style: TextStyle(
                            fontSize: Dimensions.fontMedium,
                            fontWeight: FontWeight.bold,
                            color: CustomColors.COLOR_PRIMARY,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Dimensions.sizedBoxH8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'المتبقي: ',
                          style: TextStyle(
                            fontSize: Dimensions.fontRegular,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          '${widget.remainingBags}',
                          style: TextStyle(
                            fontSize: Dimensions.fontMedium,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Dimensions.sizedBoxH24),
                    // رسالة التحذير
                    Container(
                      padding: EdgeInsets.all(Dimensions.spaceM),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(Dimensions.radiusM),
                        border: Border.all(color: Colors.red.shade300, width: 2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.warning, color: Colors.red.shade700, size: Dimensions.iconM),
                              SizedBox(width: Dimensions.spaceS),
                              Text(
                                'ممنوع التبرع المباشر في المستشفى ⚠',
                                style: TextStyle(
                                  fontSize: Dimensions.fontMedium,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red.shade700,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: Dimensions.sizedBoxH8),
                          Text(
                            'لازم تروح أي مركز تبرع رسمي تابع لوزارة الصحة\nوقول للموظف:\nتبرع موجه للمريض: ${widget.patientName}\nمستشفى: ${widget.hospitalName}',
                            style: TextStyle(
                              fontSize: Dimensions.fontRegular,
                              color: Colors.red.shade700,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: Dimensions.sizedBoxH24),
                    // زر الخط الساخن
                    CustomButton(
                      onPressed: _callHotline,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.phone, color: Colors.white, size: Dimensions.iconM),
                          SizedBox(width: Dimensions.spaceS),
                          Text(
                            'اتصل بالخط الساخن 137 📞',
                            style: TextStyle(
                              fontSize: Dimensions.fontMedium,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: Dimensions.sizedBoxH16),
                    // زر نسخ المعلومات
                    OutlinedButton(
                      onPressed: _copyPatientInfo,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: Dimensions.sizedBoxH16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
                        ),
                        side: BorderSide(color: CustomColors.COLOR_PRIMARY, width: 1.5),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.copy, color: CustomColors.COLOR_PRIMARY, size: Dimensions.iconM),
                          SizedBox(width: Dimensions.spaceS),
                          Text(
                            'نسخ اسم المريض والمستشفى',
                            style: TextStyle(
                              fontSize: Dimensions.fontRegular,
                              fontWeight: FontWeight.w600,
                              color: CustomColors.COLOR_PRIMARY,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: Dimensions.sizedBoxH16),
                    // زر تم التبرع (أخضر)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.green.shade600,
                        borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.shade600.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _confirmDonation,
                          borderRadius: BorderRadius.circular(Dimensions.buttonRadius),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: Dimensions.sizedBoxH16),
                            child: Center(
                              child: Text(
                                'تم التبرع',
                                style: TextStyle(
                                  fontSize: Dimensions.fontMedium,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: Dimensions.sizedBoxH8),
                  ],
                ),
              ),
            ),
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

