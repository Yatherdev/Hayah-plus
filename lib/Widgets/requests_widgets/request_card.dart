import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hayah/Widgets/requests_widgets/request_header_bar.dart';
import 'package:hayah/Widgets/requests_widgets/request_info_text.dart';
import 'package:provider/provider.dart';

import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/sheets/donation_info_sheet.dart';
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
  Timer? _timer;
  late String _updatedTimeText;

  @override
  void initState() {
    super.initState();
    _updatedTimeText = formatUpdatedTime(widget.request.updatedAt);
    _timer = Timer.periodic(const Duration(seconds: 30), (Timer t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      // النص بيتغير بدقة "الدقيقة" — نعيد البناء بس لو اتغير فعلاً
      final text = formatUpdatedTime(widget.request.updatedAt);
      if (text != _updatedTimeText) {
        setState(() => _updatedTimeText = text);
      }
    });
  }

  @override
  void didUpdateWidget(IncomingRequestCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.request.updatedAt != widget.request.updatedAt) {
      _updatedTimeText = formatUpdatedTime(widget.request.updatedAt);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final updatedTimeText = _updatedTimeText;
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

    if (widget.request.status == 'pending') {
      return Row(
        children: [
          Expanded(
            child: PrimaryButton(
              label: 'تبرع', icon: Icons.bloodtype, color: CustomColors.COLOR_PRIMARY, height: Dimensions.btnH,
              onTap: () => _showDonationSheet(),
            ),
          ),
          SizedBox(width: Dimensions.spaceS),

          IconChipButton(
            icon: Icons.check, bg: CustomColors.COLOR_SUCCESS_LIGHT, fg: const Color(0xFF065F46),
            onTap: () {
              HapticFeedback.mediumImpact();
              provider.updateStatus(
                requestId: widget.request.id, status: 'accepted',
                fromUid: widget.request.fromUid, bloodType: widget.request.bloodType,
              );
            },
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
    } else if (widget.request.status == 'accepted') {
      return PrimaryButton(
        label: 'تبرع', icon: Icons.bloodtype, color: CustomColors.COLOR_PRIMARY, height: Dimensions.btnH,
        onTap: () => _showDonationSheet(),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Future<void> _showDonationSheet() async {
    final provider = Provider.of<RequestProvider>(context, listen: false);

    // استخدام بيانات من RequestModel
    final patientName = widget.request.patientName ?? widget.request.fromName;
    final hospitalName = widget.request.hospitalName ?? 'مستشفى عام';
    final bagsCount = widget.request.bagsCount;
    final remainingBags = widget.request.remainingBags;

    final confirmed = await DonationInfoSheet.show(
      context,
      patientName: patientName,
      hospitalName: hospitalName,
      requiredBags: bagsCount,
      remainingBags: remainingBags,
    );

    if (confirmed != true || !mounted) return;

    HapticFeedback.mediumImpact();

    // تحديث حالة الطلب إلى "accepted" بعد تأكيد التبرع
    await provider.updateStatus(
      requestId: widget.request.id,
      status: 'accepted',
      fromUid: widget.request.fromUid,
      bloodType: widget.request.bloodType,
    );

    if (!mounted) return;
    AnimatedToast.show(
      context,
      message: 'شكراً لك على التبرع ❤',
      type: ToastType.success,
    );
  }
}