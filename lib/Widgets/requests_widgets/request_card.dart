import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hayah/Widgets/requests_widgets/request_header_bar.dart';
import 'package:hayah/Widgets/requests_widgets/request_info_text.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/dimensions.dart';
import 'regection_word_widget.dart';
import 'request_status_utils.dart';
import 'thanks_word_widget.dart';
import 'animated_scroll.dart';
import 'buttons.dart';
import 'card_shell.dart';


class IncomingRequestCard extends StatefulWidget {
  final RequestModel request;
  const IncomingRequestCard({super.key, required this.request});

  @override
  State<IncomingRequestCard> createState() => _IncomingRequestCardState();
}

class _IncomingRequestCardState extends State<IncomingRequestCard> {
  Timer? _timer; // خليها nullable عشان مفيش late errors

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (Timer t) {
      if (!mounted) {
        t.cancel(); // احترازياً لو الويجت اتشال
        return;
      }
      setState(() {}); // حدّث اللي انت عايزه
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // مهم جداً
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final updatedTimeText = formatUpdatedTime(widget.request.updatedAt);
    final address = '${widget.request.fromGovernorate} - ${widget.request.fromCenter} - ${widget.request.fromVillage}';
    final addressDisplay = address.trim().isEmpty ? 'غير متوفر' : address;

    return FadeSlide(
      child: FancyCardShell(
        header: RequestHeaderBar(status: widget.request.status, rightText: updatedTimeText),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RequestInfoText(label: "الاسم", value: widget.request.fromName, icon: Icons.person_outline),
            RequestInfoText(label: "الموقع", value: addressDisplay, icon: Icons.place_outlined),
            RequestInfoText(
              label: "فصيلة الدم", value: widget.request.bloodType,
              valueColor: CustomColors.COLOR_SECONDARY, icon: Icons.bloodtype_outlined,
            ),
            SizedBox(height: Dimensions.spaceM),
            _buildActions(),
            if (widget.request.status == 'accepted')
              const Padding(padding: EdgeInsets.only(top: 8), child: ThankYouWidget()),
            if (widget.request.status == 'rejected')
              const Padding(padding: EdgeInsets.only(top: 8), child: RejectionWordWidget()),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    final provider = Provider.of<RequestProvider>(context, listen: false);
    final phone = widget.request.fromPhone;

    if (widget.request.status == 'pending') {
      return Row(
        children: [
          Expanded(
            child: PrimaryButton(
              label: 'اتصال', icon: Icons.phone,color : CustomColors.COLOR_CALL_ICON, height: Dimensions.btnH,
              onTap: () => _call(phone),
            ),
          ),
          SizedBox(width: Dimensions.spaceS),

          IconChipButton(
            icon: Icons.check, bg: CustomColors.COLOR_SUCCESS_LIGHT, fg: const Color(0xFF065F46),
            onTap: () => provider.updateStatus(
              requestId: widget.request.id, status: 'accepted',
              fromUid: widget.request.fromUid, bloodType: widget.request.bloodType,
            ),
          ),
          SizedBox(width: Dimensions.spaceS),
          IconChipButton(
            icon: Icons.close, bg: CustomColors.COLOR_ERROR_LIGHT, fg: const Color(0xFF7F1D1D),
            onTap: () => provider.updateStatus(
              requestId: widget.request.id, status: 'rejected',
              fromUid: widget.request.fromUid, bloodType: widget.request.bloodType,
            ),
          ),
        ],
      );
    } else {
      return PrimaryButton(
        label: 'اتصال', icon: Icons.phone, color : CustomColors.COLOR_CALL_ICON, height: Dimensions.btnH,
        onTap: () => _call(phone),
      );
    }
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) { await launchUrl(uri); }
  }
}