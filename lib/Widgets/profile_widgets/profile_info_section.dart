import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Provider/profile_provider.dart';
import '../../../Utils/dimensions.dart';
import 'last_donate_sheet.dart';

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
        title: "المنطقه",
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.cardRadius),
        ),
        child: ListTile(
          leading: CircleAvatar(
            radius: Dimensions.iconL / 2,
            backgroundColor: Colors.red.shade100,
            child: Icon(
              icon,
              color: Colors.redAccent,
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
    // لو مش في وضع تعديل: نص ثابت
    if (!provider.editMode) {
      return Text(
        controller.text.isNotEmpty ? controller.text : 'غير محدد',
        textAlign: TextAlign.right,
        style: TextStyle(fontSize: Dimensions.fontRegular),
      );
    }

    // في وضع تعديل:
    if (isDateField) {
      // lastDonate: يفتح BottomSheet
      return _LastDonatePickerButton(
        currentValue: controller.text,
        onTap: () => LastDonateSheet.show(context, provider),
      );
    }

    // الحقول العادية
    return SizedBox(
      width: 140.w,
      child: TextField(
        controller: controller,
        textAlign: TextAlign.left,
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: 'أدخل القيمة',
        ),
        style: TextStyle(fontSize: Dimensions.textFieldFontSize),
      ),
    );
  }
}

class _LastDonatePickerButton extends StatelessWidget {
  final String currentValue;
  final VoidCallback onTap;

  const _LastDonatePickerButton({
    required this.currentValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140.w,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(Dimensions.radiusS),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
            Expanded(
              child: Text(
                currentValue.isNotEmpty ? currentValue : 'اختر التاريخ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: Dimensions.fontSmall,
                  color: currentValue.isNotEmpty
                      ? Colors.black
                      : Colors.grey[500],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}