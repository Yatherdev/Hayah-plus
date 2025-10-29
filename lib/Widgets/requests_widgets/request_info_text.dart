import 'package:flutter/material.dart';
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
    return Container(
      padding: EdgeInsets.symmetric(vertical: Dimensions.spaceXXXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الأيقونة
          if (icon != null) ...[
            Icon(
              icon,
              size: Dimensions.iconSizeXS,
              color: Colors.grey[500],
            ),
            SizedBox(width: Dimensions.spaceS),
          ],

          // المحتوى
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label و Value في سطر واحد
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '$label: ',
                        style: TextStyle(
                          fontSize: Dimensions.fontRegular,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                      ),
                      TextSpan(
                        text: value,
                        style: TextStyle(
                          fontSize: Dimensions.fontRegular,
                          fontWeight: FontWeight.w600,
                          color: valueColor ?? Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}