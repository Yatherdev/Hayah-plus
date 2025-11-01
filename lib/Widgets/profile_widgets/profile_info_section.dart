import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Provider/profile_provider.dart';
import '../../../Utils/dimensions.dart';
import '../../../Utils/custom_color.dart';
// ← عدّل المسار ده لو ملف الشيت في مكان مختلف عندك
import '../../Widgets/Sheets/last_donate_sheet.dart';

class ProfileInfoSection {
  static List<Widget> buildInfoCards({
    required BuildContext context,
    required ProfileProvider provider,
  }) {
    return [
      ProfileInfoTile(
        title: "رقم الهاتف",
        fieldKey: 'phone',
        icon: Icons.phone,
        provider: provider,
        isDateField: false,
      ),
      ProfileInfoTile(
        title: "المحافظة",
        fieldKey: 'governorate',
        icon: Icons.location_on,
        provider: provider,
        isDateField: false,
      ),
      ProfileInfoTile(
        title: "المركز",
        fieldKey: 'center',
        icon: Icons.map,
        provider: provider,
        isDateField: false,
      ),
      ProfileInfoTile(
        title: "المنطقة",
        fieldKey: 'village',
        icon: Icons.home,
        provider: provider,
        isDateField: false,
      ),
      ProfileInfoTile(
        title: "تاريخ آخر تبرع",
        fieldKey: 'lastDonate',
        icon: Icons.timer,
        provider: provider,
        isDateField: true,
      ),
    ];
  }
}

class ProfileInfoTile extends StatelessWidget {
  final String title;
  final String fieldKey;
  final IconData icon;
  final ProfileProvider provider;
  final bool isDateField;

  const ProfileInfoTile({
    super.key,
    required this.title,
    required this.fieldKey,
    required this.icon,
    required this.provider,
    required this.isDateField,
  });

  @override
  Widget build(BuildContext context) {
    final controller = provider.controllers[fieldKey];
    if (controller == null) return const SizedBox();

    return FadeInUp(
      duration: const Duration(milliseconds: 400),
      child: Card(
        elevation: Dimensions.cardElevation,
        color: CustomColors.COLOR_WHITE,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.cardRadius),
        ),
        child: ListTile(
          leading: CircleAvatar(
            radius: Dimensions.iconL / 2,
            backgroundColor: Colors.red.shade100,
            child: Icon(
              icon,
              color: CustomColors.COLOR_PRIMARY,
              size: Dimensions.iconM,
            ),
          ),
          title: Text(
            title,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: Dimensions.fontRegular,
            ),
          ),
          trailing: _buildTrailing(context, controller),
        ),
      ),
    );
  }

  Widget _buildTrailing(
      BuildContext context,
      TextEditingController controller,
      ) {
    // عرض ثابت لو مش في وضع تعديل
    if (!provider.editMode) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 160.w),
        child: Text(
          controller.text.isNotEmpty ? controller.text : 'غير محدد',
          textAlign: TextAlign.right,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: Dimensions.fontRegular),
        ),
      );
    }

    if (isDateField) {
      return _LastDonatePickerButton(
        currentValue: controller.text,
        onTap: () async {
          final picked = await LastDonateSheet.pick(context);
          if (picked != null && picked.isNotEmpty) {
            controller.text = picked;
            provider.notifyListeners();
          }
        },
      );
    }

    // الحقول النصية العادية
    return SizedBox(
      width: 150.w,
      child: TextField(
        controller: controller,
        textAlign: TextAlign.left,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: Dimensions.textFieldPadding * .8,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
            borderSide: BorderSide(color: CustomColors.COLOR_WHITE),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
            borderSide: const BorderSide(color: CustomColors.COLOR_PRIMARY, width: 1.2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Dimensions.textFieldRadius),
            borderSide: BorderSide(color: CustomColors.COLOR_WHITE),
          ),
          hintText: 'أدخل القيمة',
        ),
        style: TextStyle(fontSize: Dimensions.textFieldFontSize),
      ),
    );
  }
}

class _LastDonatePickerButton extends StatelessWidget {
  final String currentValue;
  final Future<void> Function() onTap;

  const _LastDonatePickerButton({
    required this.currentValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(Dimensions.radiusS),
      onTap: onTap,
      child: Container(
        width: 150.w,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(Dimensions.radiusS),
          border: Border.all(color: Colors.redAccent.withOpacity(.15)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.keyboard_arrow_down_rounded, color: Colors.grey[600], size: 20),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                currentValue.isNotEmpty ? currentValue : 'اختر التاريخ',
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: Dimensions.fontSmall,
                  color: currentValue.isNotEmpty ? Colors.black87 : Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}