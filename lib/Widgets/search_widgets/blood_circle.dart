import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hayah/Utils/dimensions.dart';

class BloodCircle extends StatelessWidget {
  final String bloodType;
  final Color color;

  const BloodCircle({
    super.key,
    required this.bloodType,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Dimensions.hoverAnimDuration,
      curve: Curves.easeOut,
      width: Dimensions.bloodCircleSize,
      height: Dimensions.bloodCircleSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: .08),
        border: Border.all(
          color: color.withValues(alpha: .4),
          width: Dimensions.bloodCircleBorderWidth,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        bloodType,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: Dimensions.fontMedium - 2.sp,
          height: 1,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}