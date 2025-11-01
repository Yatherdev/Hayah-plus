import 'package:flutter/material.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/dimensions.dart';


class RequestInfoText extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final IconData? icon;

  const RequestInfoText({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Dimensions.spaceXXXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: Dimensions.iconSizeXS, color: CustomColors.COLOR_TEXT_SECONDARY),
            SizedBox(width: Dimensions.spaceS),
          ],
          Expanded(
            child: RichText(
              textDirection: TextDirection.rtl,
              text: TextSpan(children: [
                TextSpan(
                  text: '$label: ',
                  style: TextStyle(
                    fontSize: Dimensions.fontRegular,
                    fontWeight: FontWeight.w600,
                    color: CustomColors.COLOR_TEXT_SECONDARY,
                    height: 1.05,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: Dimensions.fontRegular,
                    fontWeight: FontWeight.w700,
                    color: valueColor ?? CustomColors.COLOR_TEXT_PRIMARY,
                    height: 1.05,
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}