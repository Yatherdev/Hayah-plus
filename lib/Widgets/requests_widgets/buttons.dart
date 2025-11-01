import 'package:flutter/material.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/dimensions.dart';


class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final Color color;
  final double height;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = CustomColors.COLOR_SUCCESS,
    this.height = 0, // 0 => استخدم Dimensions.btnH
  });

  @override
  Widget build(BuildContext context) {
    final h = height == 0 ? Dimensions.btnH : height;
    return SizedBox(
      height: h,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: Dimensions.iconM, color: CustomColors.COLOR_WHITE),
                SizedBox(width: Dimensions.spaceXS),
              ],
              Text(
                label,
                style: TextStyle(
                  color: CustomColors.COLOR_WHITE,
                  fontSize: Dimensions.fontRegular,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IconChipButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color bg;
  final Color fg;
  final double size;
  final color;

  const IconChipButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.bg = CustomColors.COLOR_WHITE,
    this.fg = CustomColors.COLOR_TEXT_SECONDARY,
    this.size = 32,
    this.color
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size, height: size,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        child: InkWell(
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          onTap: onTap,
          child: Center(
            child: Icon(icon, size: Dimensions.iconS, color: fg),
          ),
        ),
      ),
    );
  }
}