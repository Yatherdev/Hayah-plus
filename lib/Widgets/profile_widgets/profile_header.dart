import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

import 'package:hayah/Model/user_model.dart';
import 'package:hayah/Utils/dimensions.dart';
import 'package:hayah/Utils/custom_color.dart';

class ProfileHeader extends StatelessWidget {
  final UserData? userData;
  const ProfileHeader({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return FadeInDown(
      duration: const Duration(milliseconds: 600),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          vertical: Dimensions.sizedBoxH24,
          horizontal: Dimensions.screenPadding,
        ),
        decoration: BoxDecoration(
          color: CustomColors.COLOR_PRIMARY,
          borderRadius: BorderRadius.circular(Dimensions.radiusL),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withValues(alpha: .4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: Dimensions.sizedBoxH32,
              backgroundImage:
              const AssetImage('assets/images/person.png'),
            ),
            SizedBox(height: Dimensions.sizedBoxH8),
            Text(
              userData != null
                  ? "${userData!.firstName} ${userData!.secondName}"
                  : "مستخدم",
              style: TextStyle(
                fontSize: Dimensions.fontLarge,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Dimensions.sizedBoxH4),
            _BloodTypeChip(bloodType: userData?.bloodType),
          ],
        ),
      ),
    );
  }
}

class _BloodTypeChip extends StatelessWidget {
  final String? bloodType;
  const _BloodTypeChip({required this.bloodType});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: Dimensions.sizedBoxH4,
        horizontal: Dimensions.sizedBoxW16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
      ),
      child: Text(
        "فصيلة الدم: ${bloodType ?? 'غير محدد'}",
        style: TextStyle(
          color: Colors.redAccent,
          fontWeight: FontWeight.w600,
          fontSize: Dimensions.fontMedium,
        ),
      ),
    );
  }
}