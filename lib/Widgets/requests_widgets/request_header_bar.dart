import 'package:flutter/material.dart';
import '../../Utils/dimensions.dart';
import 'request_status_utils.dart';

class RequestHeaderBar extends StatelessWidget {
  final String status;
  final String rightText;

  const RequestHeaderBar({
    super.key,
    required this.status,
    required this.rightText,
  });

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    final lightColor = statusLightColor(status);
    final statusText = statusTextLabel(status);
    final icon = statusIcon(status);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.spaceL,
        vertical: Dimensions.spaceXS,
      ),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Dimensions.radiusL),
          topRight: Radius.circular(Dimensions.radiusL),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // التاريخ
          Flexible(
            child: Text(
              rightText,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: Dimensions.fontSmall,
                fontWeight: FontWeight.w500,
              ),
              textDirection: TextDirection.rtl,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // الحالة مع أيقونة
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.spaceS,
              vertical: 2.0,
            ),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(Dimensions.radiusS),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 12, color: Colors.white),
                SizedBox(width: Dimensions.spaceXXS),
                Text(
                  statusText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: Dimensions.fontTiny,
                    fontWeight: FontWeight.bold,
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