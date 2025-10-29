import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/custom_toast.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/Dialogs/custom_confirm_dialog.dart';
import 'request_header_bar.dart';
import 'request_info_text.dart';
import 'request_status_utils.dart';

class MyRequestCard extends StatefulWidget {
  final RequestModel request;

  const MyRequestCard({super.key, required this.request});

  @override
  State<MyRequestCard> createState() => _MyRequestCardState();
}

class _MyRequestCardState extends State<MyRequestCard> {
  late Timer _timer;
  String _lastDonateText = 'جاري التحميل...';

  @override
  void initState() {
    super.initState();
    _loadLastDonate();
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) _loadLastDonate();
    });
  }

  Future<void> _loadLastDonate() async {
    try {
      final provider = Provider.of<RequestProvider>(context, listen: false);
      final userData = await provider.getUserData(widget.request.toUid);

      if (mounted) {
        setState(() {
          _lastDonateText = userData?.lastDonate != null
              ? formatLastDonateDate(DateTime.tryParse(userData!.lastDonate!))
              : 'لم يتبرع من قبل';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _lastDonateText = 'غير معروف');
      }
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final address = '${widget.request.toGovernorate} - ${widget.request.toCenter} - ${widget.request.toVillage}';
    final addressDisplay = address.isEmpty ? 'غير متوفر' : address;

    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.spaceL),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Dimensions.radiusL),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6, offset: const Offset(0, 1))],
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RequestHeaderBar(
            status: widget.request.status,
            rightText: "آخر تبرع: $_lastDonateText",
          ),
          Padding(
            padding: EdgeInsets.all(Dimensions.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RequestInfoText(label: "المتبرع", value: widget.request.toName),
                RequestInfoText(label: "الموقع", value: addressDisplay),
                RequestInfoText(
                  label: "فصيلة الدم",
                  value: widget.request.bloodType,
                  valueColor: const Color(0xFFDC2626),
                ),
                SizedBox(height: Dimensions.spaceM),
                _buildActions(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    final phone = widget.request.toPhone;
    final status = widget.request.status;

    if (status == 'accepted') {
      return _buildCallButton(phone);
    } else if (status == 'pending' || status == 'rejected') {
      return Row(
        children: [
          Expanded(child: _buildCallButton(phone)),
          SizedBox(width: Dimensions.spaceS),
          _buildDeleteButton(),
        ],
      );
    } else {
      return _buildDeleteButton();
    }
  }

  Widget _buildCallButton(String phone) {
    return Container(
      height: 28,
      child: Material(
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        color: const Color(0xFF10B981),
        child: InkWell(
          onTap: () => _call(phone),
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.phone, size: 12, color: Colors.white),
              SizedBox(width: Dimensions.spaceXS),
              Text('اتصال', style: TextStyle(color: Colors.white, fontSize: Dimensions.fontSmall, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return Container(
      width: 28, height: 28,
      child: Material(
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        color: Colors.grey[100],
        child: InkWell(
          onTap: _showDeleteConfirmation,
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          child: Icon(Icons.delete_outline, size: 14, color: Colors.grey[600]),
        ),
      ),
    );
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _showDeleteConfirmation() async {
    final provider = Provider.of<RequestProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (_) => CustomConfirmDialog(
        title: 'تأكيد الحذف',
        message: 'هل أنت متأكد من حذف هذا الطلب؟',
        confirmText: 'حذف',
        confirmColor: Colors.red.shade700,
        onConfirm: () async {
          try {
            await provider.deleteRequest(widget.request.id);
            if (mounted) {
              AnimatedToast.show(
                context,
                message: 'تم الحذف بنجاح',
                type: ToastType.success,
              );
            }
          } catch (e) {
            if (mounted) {
              AnimatedToast.show(
                context,
                message: 'خطأ في الحذف: $e',
                type: ToastType.error,
              );
            }
          }
        },
      ),
    );
  }
}