import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hayah/Widgets/requests_widgets/request_header_bar.dart';
import 'package:hayah/Widgets/requests_widgets/request_info_text.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/custom_color.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../Dialogs/app_dialog.dart';
import '../Dialogs/delete_dialog.dart';
import 'request_status_utils.dart';
import 'animated_scroll.dart';
import 'buttons.dart';
import 'card_shell.dart';

class MyRequestCard extends StatefulWidget {
  final RequestModel request;

  const MyRequestCard({super.key, required this.request});

  @override
  State<MyRequestCard> createState() => _MyRequestCardState();
}

class _MyRequestCardState extends State<MyRequestCard> {
  String _lastDonateText = 'جاري التحميل...';
  Timer? _timer; // خليها nullable عشان مفيش late errors

  @override
  void initState() {
    super.initState();
    _loadLastDonate();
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

  Future<void> _loadLastDonate() async {
    try {
      final provider = Provider.of<RequestProvider>(context, listen: false);
      final userData = await provider.getUserData(widget.request.toUid);
      if (!mounted) return;
      setState(() {
        _lastDonateText = userData?.lastDonate != null
            ? formatLastDonateDate(DateTime.tryParse(userData!.lastDonate!))
            : 'لم يتبرع من قبل';
      });
    } catch (_) {
      if (mounted) setState(() => _lastDonateText = 'غير معروف');
    }
  }

  @override
  Widget build(BuildContext context) {
    final address =
        '${widget.request.toGovernorate} - ${widget.request.toCenter} - ${widget.request.toVillage}';
    final addressDisplay = address.trim().isEmpty ? 'غير متوفر' : address;

    return FadeSlide(
      child: FancyCardShell(
        header: RequestHeaderBar(
          status: widget.request.status,
          rightText: "آخر تبرع: $_lastDonateText",
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RequestInfoText(
              label: "المتبرع",
              value: widget.request.toName,
              icon: Icons.person_outline,
            ),
            RequestInfoText(
              label: "الموقع",
              value: addressDisplay,
              icon: Icons.place_outlined,
            ),
            RequestInfoText(
              label: "فصيلة الدم",
              value: widget.request.bloodType,
              valueColor: CustomColors.COLOR_SECONDARY,
              icon: Icons.bloodtype_outlined,
            ),
            SizedBox(height: Dimensions.spaceM),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    final phone = widget.request.toPhone;
    final status = widget.request.status;

    if (status == 'accepted' || status == 'pending' || status == 'rejected') {
      return Row(
        children: [
          Expanded(
            child: PrimaryButton(
              label: 'اتصال',
              icon: Icons.phone,
              onTap: () => _call(phone),
              color: CustomColors.COLOR_CALL_ICON,
            ),
          ),
          SizedBox(width: Dimensions.spaceS),
          IconChipButton(
            icon: Icons.delete_outline,
            color: CustomColors.COLOR_ERROR_LIGHT,
            onTap: _showDeleteConfirmation,
          ),
        ],
      );
    } else {
      return Align(
        alignment: Alignment.centerLeft,
        child: IconChipButton(
          icon: Icons.delete_outline,
          color: Colors.red,
          onTap: _showDeleteConfirmation,
        ),
      );
    }
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      AnimatedToast.show(
        context,
        message: 'تعذّر بدء المكالمة',
        type: ToastType.error,
      );
    }
  }

  Future<void> _showDeleteConfirmation() async {
    final provider = Provider.of<RequestProvider>(context, listen: false);

    // استدعاء الديالوج الجديد
    final result = await showDeleteDialog(context);

    // لو المستخدم أكد الحذف
    if (result == DialogResult.confirmed) {
      try {
        await provider.deleteRequest(widget.request.id);
        if (!mounted) return;

        AnimatedToast.show(
          context,
          message: 'تم الحذف بنجاح',
          type: ToastType.success,
        );
      } catch (e) {
        if (!mounted) return;

        AnimatedToast.show(
          context,
          message: 'حدث خطأ أثناء الحذف: $e',
          type: ToastType.error,
        );
      }
    }
  }
}
