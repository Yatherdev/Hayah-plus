import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hayah/Utils/dimensions.dart';
import 'package:hayah/Model/user_model.dart';
import 'package:hayah/Provider/search_provider.dart';
import 'package:hayah/Services/donor_status_service.dart';
import 'package:hayah/Widgets/requests_widgets/request_status_utils.dart';
import 'blood_circle.dart';
import 'icon_action_button.dart';


class UserCardWidget extends StatefulWidget {
  final UserData user;
  final VoidCallback onSendRequest;

  const UserCardWidget({
    super.key,
    required this.user,
    required this.onSendRequest,
  });

  @override
  State<UserCardWidget> createState() => _UserCardWidgetState();
}

class _UserCardWidgetState extends State<UserCardWidget> {
  bool _pressed = false;
  String? _donorStatus;
  final DonorStatusService _statusService = DonorStatusService();

  @override
  void initState() {
    super.initState();
    _loadDonorStatus();
  }

  Future<void> _loadDonorStatus() async {
    final searchProvider = Provider.of<SearchProvider>(context, listen: false);
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;
    
    if (currentUserId == null || searchProvider.currentRequestId == null) {
      return;
    }

    try {
      final status = await _statusService.getDonorStatus(
        fromUserId: currentUserId,
        toUserId: widget.user.id,
        requestId: searchProvider.currentRequestId,
      );

      if (mounted) {
        setState(() {
          _donorStatus = status;
        });
      }
    } catch (e) {
      // Ignore errors
    }
  }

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
                color: Colors.black.withValues(alpha: _pressed ? 0.02 : 0.04),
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
                          color: accentRed.withValues(alpha: .9),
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
                    // عرض حالة المتبرع إذا كانت موجودة
                    if (_donorStatus != null) ...[
                      SizedBox(height: Dimensions.spaceXXS),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: Dimensions.spaceS,
                          vertical: Dimensions.spaceXXS,
                        ),
                        decoration: BoxDecoration(
                          color: statusLightColor(_donorStatus!),
                          borderRadius: BorderRadius.circular(Dimensions.radiusS),
                          border: Border.all(
                            color: statusColor(_donorStatus!),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              statusIcon(_donorStatus!),
                              size: Dimensions.iconSizeXS,
                              color: statusColor(_donorStatus!),
                            ),
                            SizedBox(width: Dimensions.spaceXXS),
                            Text(
                              statusTextLabel(_donorStatus!),
                              style: TextStyle(
                                fontSize: Dimensions.fontSmall - 1,
                                fontWeight: FontWeight.w600,
                                color: statusColor(_donorStatus!),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: Dimensions.spaceM),
              IconActionButton(
                icon: Icons.bloodtype_rounded,
                color: accentRed,
                onTap: widget.onSendRequest,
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