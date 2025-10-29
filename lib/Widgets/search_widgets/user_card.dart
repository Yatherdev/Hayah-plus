import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../Utils/dimensions.dart';
import '../../../Model/user_model.dart';
import 'blood_circle.dart';
import 'icon_action_button.dart';


class UserCardWidget extends StatefulWidget {
  final UserData user;
  final VoidCallback onCall;
  final VoidCallback onSendRequest;

  const UserCardWidget({
    super.key,
    required this.user,
    required this.onCall,
    required this.onSendRequest,
  });

  @override
  State<UserCardWidget> createState() => _UserCardWidgetState();
}

class _UserCardWidgetState extends State<UserCardWidget> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final String address =
        '${widget.user.governorate} - ${widget.user.center} - ${widget.user.village}';

    final String lastDonateDisplay =
    (widget.user.lastDonate != null && widget.user.lastDonate!.isNotEmpty)
        ? _formatLastDonate(widget.user.lastDonate!)
        : 'لا يوجد سجل حديث';

    final Color accentRed = Colors.redAccent;
    final Color textMain = Colors.black87;
    final Color textSub = Colors.grey.shade600;
    final Color dividerColor = Colors.grey.shade300;

    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: Dimensions.cardPressAnimDuration,
        scale: _pressed ? 0.98 : 1.0,
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: Dimensions.hoverAnimDuration,
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.only(bottom: Dimensions.spaceXXS),
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.spaceM,
            vertical: Dimensions.spaceM,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Dimensions.radiusM),
            border: Border.all(
              color: dividerColor,
              width: Dimensions.cardBorderWidth,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_pressed ? 0.02 : 0.04),
                blurRadius: _pressed ? 6 : 12,
                offset: Offset(0, _pressed ? 3 : 6),
              ),
            ],
          ),
          child: Row(
            textDirection: TextDirection.rtl,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BloodCircle(
                bloodType: widget.user.bloodType,
                color: accentRed,
              ),
              SizedBox(width: Dimensions.spaceM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.user.firstName} ${widget.user.secondName}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: Dimensions.fontMedium + 1.sp,
                        color: textMain,
                        height: 1.25,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: Dimensions.spaceXXS),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          size: Dimensions.iconXS,
                          color: accentRed.withOpacity(.9),
                        ),
                        SizedBox(width: Dimensions.spaceXXS),
                        Expanded(
                          child: Text(
                            address,
                            style: TextStyle(
                              fontSize: Dimensions.fontSmall,
                              color: textSub,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: Dimensions.spaceXXS),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.timer_rounded,
                          size: Dimensions.iconSizeXS,
                          color: textSub,
                        ),
                        SizedBox(width: Dimensions.spaceXXS),
                        Flexible(
                          child: Text(
                            lastDonateDisplay,
                            style: TextStyle(
                              fontSize: Dimensions.fontSmall,
                              color: textSub,
                              fontWeight: FontWeight.w500,
                              height: 1.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: Dimensions.spaceM),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconActionButton(
                    icon: Icons.call_rounded,
                    color: Colors.green.shade600,
                    onTap: widget.onCall,
                  ),
                  SizedBox(height: Dimensions.spaceS),
                  IconActionButton(
                    icon: Icons.bloodtype_rounded,
                    color: accentRed,
                    onTap: widget.onSendRequest,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatLastDonate(String raw) {
    final date = DateTime.tryParse(raw);
    if (date == null) return raw;
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays < 1) return 'مؤخراً';

    if (diff.inDays < 30) {
      final d = diff.inDays;
      if (d == 1) return 'منذ يوم';
      if (d == 2) return 'منذ يومين';
      if (d <= 10) return 'منذ $d أيام';
      return 'منذ $d يوماً';
    }

    if (diff.inDays < 365) {
      final m = (diff.inDays / 30).floor();
      if (m == 1) return 'منذ شهر';
      if (m == 2) return 'منذ شهرين';
      if (m <= 10) return 'منذ $m أشهر';
      return 'منذ $m شهراً';
    }

    final y = (diff.inDays / 365).floor();
    if (y == 1) return 'منذ سنة';
    if (y == 2) return 'منذ سنتين';
    return 'منذ $y سنوات';
  }
}