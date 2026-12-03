import 'package:flutter/material.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/dimensions.dart';
import 'request_status_utils.dart';

class RequestHeaderBar extends StatelessWidget {
  final String status;
  final String rightText;
  const RequestHeaderBar({super.key, required this.status, required this.rightText});

  @override
  Widget build(BuildContext context) {
    final color     = statusColor(status);
    final light     = statusLightColor(status);
    final statusTxt = statusTextLabel(status);
    final icon      = statusIcon(status);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.spaceL,
        vertical: Dimensions.spaceXXS,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [light, CustomColors.COLOR_WHITE],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Dimensions.radiusL),
          topRight: Radius.circular(Dimensions.radiusL),
        ),
      ),      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              rightText,
              style: TextStyle(
                color: CustomColors.COLOR_TEXT_SECONDARY,
                fontSize: Dimensions.fontSmall,
                fontWeight: FontWeight.w500,
                height: 1.05,
              ),
              textDirection: TextDirection.rtl,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: Dimensions.spaceS, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(Dimensions.radiusS),
              boxShadow: [BoxShadow(color: color.withValues(alpha: .25), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: Dimensions.iconXS, color: CustomColors.COLOR_WHITE),
                SizedBox(width: Dimensions.spaceXXS),
                Text(
                  statusTxt,
                  style: TextStyle(
                    color: CustomColors.COLOR_WHITE,
                    fontSize: Dimensions.fontTiny,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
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