import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/regection_word_widget.dart';
import '../../Widgets/thanks_word_widget.dart';
import 'request_header_bar.dart';
import 'request_info_text.dart';
import 'request_status_utils.dart';

class IncomingRequestCard extends StatefulWidget {
  final RequestModel request;

  const IncomingRequestCard({super.key, required this.request});

  @override
  State<IncomingRequestCard> createState() => _IncomingRequestCardState();
}

class _IncomingRequestCardState extends State<IncomingRequestCard> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ استخدام updatedAt بدل timestamp
    final updatedTimeText = formatUpdatedTime(widget.request.updatedAt);
    final address = '${widget.request.fromGovernorate} - ${widget.request.fromCenter} - ${widget.request.fromVillage}';
    final addressDisplay = address.isEmpty ? 'غير متوفر' : address;

    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.spaceL),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ Header - بيستخدم updatedAt
          RequestHeaderBar(
            status: widget.request.status,
            rightText: updatedTimeText,
          ),
          Padding(
            padding: EdgeInsets.all(Dimensions.cardPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RequestInfoText(
                  label: "الاسم",
                  value: widget.request.fromName,
                ),
                RequestInfoText(
                  label: "الموقع",
                  value: addressDisplay,
                ),
                RequestInfoText(
                  label: "فصيلة الدم",
                  value: widget.request.bloodType,
                  valueColor: const Color(0xFFDC2626),
                ),

                SizedBox(height: Dimensions.spaceM),
                _buildUltraCompactIncomingActions(),

                // ✅ الرسائل الخاصة
                if (widget.request.status == 'accepted')
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: ThankYouWidget(),
                  ),
                if (widget.request.status == 'rejected')
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: RejectionWordWidget(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUltraCompactIncomingActions() {
    final provider = Provider.of<RequestProvider>(context, listen: false);
    final phone = widget.request.fromPhone;

    if (widget.request.status == 'pending') {
      return Row(
        children: [
          _buildMiniActionButton(
            icon: Icons.check,
            color: Colors.green,
            onTap: () => provider.updateStatus(
              requestId: widget.request.id,
              status: 'accepted',
              fromUid: widget.request.fromUid,
              bloodType: widget.request.bloodType,
            ),
          ),
          SizedBox(width: Dimensions.spaceS),
          _buildMiniActionButton(
            icon: Icons.close,
            color: Colors.red,
            onTap: () => provider.updateStatus(
              requestId: widget.request.id,
              status: 'rejected',
              fromUid: widget.request.fromUid,
              bloodType: widget.request.bloodType,
            ),
          ),
          SizedBox(width: Dimensions.spaceS),
          Expanded(child: _buildMiniCallButton(phone)),
        ],
      );
    } else {
      return _buildMiniCallButton(phone);
    }
  }

  Widget _buildMiniActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      width: 28.0,
      height: 28.0,
      child: Material(
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        color: color,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          child: Icon(icon, size: 14, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildMiniCallButton(String phone) {
    return Container(
      height: 28.0,
      child: Material(
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        color: Colors.blue,
        child: InkWell(
          onTap: () => _call(phone),
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.phone, size: 12, color: Colors.white),
              SizedBox(width: Dimensions.spaceXS),
              Text(
                'اتصال',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: Dimensions.fontSmall,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}