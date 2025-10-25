// lib/presentation/Widgets/request_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/regection_word_widget.dart';
import '../../Widgets/thanks_word_widget.dart';
import 'Dialogs/custom_confirm_dialog.dart';

class RequestCard extends StatelessWidget {
  final RequestModel request;
  final bool isIncoming;

  const RequestCard({
    super.key,
    required this.request,
    this.isIncoming = true,
  });

  @override
  Widget build(BuildContext context) {
    final status = request.status;
    final color = _statusColor(status);
    final statusText = _statusText(status);
    final formattedDate = isIncoming ? _formatDate(request.timestamp) : '';
    final name = isIncoming ? request.fromName : request.toName;
    final governorate = isIncoming ? request.fromGovernorate : request.toGovernorate;
    final center = isIncoming ? request.fromCenter : request.toCenter;
    final village = isIncoming ? request.fromVillage : request.toVillage;
    final address = '$governorate - $center - $village';
    final phone = isIncoming ? request.fromPhone : request.toPhone;
    final bloodType = request.bloodType;

    final leftText = "الحالة : $statusText";
    final rightText = isIncoming ? "تاريخ الطلب : $formattedDate" : "فصيلة الدم : $bloodType";

    final addressDisplay = address.isEmpty
        ? (isIncoming ? 'غير متوفر' : 'الموقع غير متوفر')
        : address;

    return Container(
      margin: EdgeInsets.only(bottom: Dimensions.spaceL),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusL),
        gradient: LinearGradient(
          colors: [Colors.white, Colors.grey[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          _HeaderBar(color: color, leftText: leftText, rightText: rightText),
          Padding(
            padding: EdgeInsets.all(Dimensions.cardPadding),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: isIncoming
                                ? [
                              _InfoText(label: "الإســم", value: name),
                              _InfoText(label: "الموقع", value: addressDisplay),
                              _InfoText(
                                label: "فصيلة الدم المطلوبه",
                                value: bloodType,
                                valueColor: Colors.red,
                              ),
                            ]
                                : [
                              _InfoText(label: "الإســم", value: name),
                              _InfoText(label: "الموقع", value: addressDisplay),
                              _InfoText(label: "رقم المحمول", value: phone),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: Dimensions.spaceS),
                      _Actions(request: request, isIncoming: isIncoming),
                      if (isIncoming && status == 'accepted')
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: ThankYouWidget(),
                        ),
                      if (isIncoming && status == 'rejected')
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: RejectionWordWidget(),
                        ),
                      if (!isIncoming && status == 'rejected')
                        const Center(
                          child: Text(
                            'المتبرع رفض الطلب — غير متاح للتبرع الآن',
                            style: TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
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

  // ✅ تنسيقات الحالة
  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'accepted':
        return 'مقبول';
      case 'rejected':
        return 'مرفوض';
      default:
        return 'قيد الانتظار';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final sameDay = date.year == now.year && date.month == now.month && date.day == now.day;
    return sameDay
        ? '${date.hour}:${date.minute.toString().padLeft(2, '0')}'
        : '${date.day}/${date.month}/${date.year}';
  }
}

class _HeaderBar extends StatelessWidget {
  final Color color;
  final String leftText;
  final String rightText;

  const _HeaderBar({
    required this.color,
    required this.leftText,
    required this.rightText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.spaceS,
        vertical: Dimensions.spaceXS,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Dimensions.radiusL),
          topRight: Radius.circular(Dimensions.radiusL),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(rightText, style: _headerStyle, textDirection: TextDirection.rtl),
          Text(leftText, style: _headerStyle),
        ],
      ),
    );
  }

  TextStyle get _headerStyle => TextStyle(
    color: Colors.white,
    fontSize: Dimensions.fontSmall,
    fontWeight: FontWeight.bold,
  );
}

class _InfoText extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoText({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      "$label : $value",
      style: TextStyle(
        fontSize: Dimensions.fontSmall,
        fontWeight: FontWeight.bold,
        color: valueColor ?? Colors.grey[700],
      ),
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _Actions extends StatelessWidget {
  final RequestModel request;
  final bool isIncoming;

  const _Actions({
    required this.request,
    required this.isIncoming,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RequestProvider>(context, listen: false);
    final phone = isIncoming ? request.fromPhone : request.toPhone;

    if (isIncoming) {
      return Row(
        children: request.status == 'pending'
            ? [
          _ActionButton(
            icon: Icons.check,
            label: 'قبول',
            color: Colors.green,
            onTap: () => provider.updateStatus(
              requestId: request.id,
              status: 'accepted',
              fromUid: request.fromUid,
              bloodType: request.bloodType,
            ),
          ),
          _space,
          _ActionButton(
            icon: Icons.close,
            label: 'رفض',
            color: Colors.red,
            onTap: () => provider.updateStatus(
              requestId: request.id,
              status: 'rejected',
              fromUid: request.fromUid,
              bloodType: request.bloodType,
            ),
          ),
          _space,
          _ActionButton(
            icon: Icons.phone,
            label: 'اتصال',
            color: Colors.blue,
            onTap: () => _call(phone),
          ),
        ]
            : [
          _ActionButton(
            icon: Icons.phone,
            label: 'اتصال',
            color: Colors.blue,
            onTap: () => _call(phone),
          ),
          _space,
          _ActionButton(
            icon: Icons.delete,
            label: 'حذف',
            color: Colors.orange,
            onTap: () => _confirmDelete(context, provider, request.id),
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (request.status == 'accepted')
            ElevatedButton.icon(
              onPressed: () => _call(phone),
              icon: Icon(Icons.phone, size: Dimensions.buttonIconSize),
              label: const Text(
                'إتصل بالمتبرع',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: Dimensions.spaceXS),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Dimensions.radiusS),
                ),
              ),
            ),
          if (request.status == 'pending' || request.status == 'rejected')
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _call(phone),
                  icon: Icon(Icons.phone, size: Dimensions.buttonIconSize),
                  label: const Text(
                    'إتصل بالمتبرع',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: Dimensions.spaceXS,horizontal: Dimensions.spaceL),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusS),
                    ),
                  ),
                ),

                ElevatedButton.icon(
                  onPressed: () => _confirmDelete(context, provider, request.id),
                  icon: Icon(Icons.delete, size: Dimensions.buttonIconSize),
                  label: const Text('حذف الطلب'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: Dimensions.spaceXS,horizontal: Dimensions.spaceL),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Dimensions.radiusS),
                    ),
                  ),
                ),

              ],
            ),
        ],
      );
    }
  }

  Widget get _space => SizedBox(width: Dimensions.spaceS);

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }


  Future<void> _confirmDelete(
      BuildContext context, RequestProvider prov, String id) async {
    showDialog(
      context: context,
      builder: (_) => CustomConfirmDialog(
        title: 'تأكيد الحذف',
        message: 'هل أنت متأكد من حذف هذا الطلب؟',
        confirmText: 'حذف',
        confirmColor: Colors.red.shade700,
        onConfirm: () async {
          try {
            await prov.deleteRequest(id); // ✅ حذف فعلي من Supabase
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم حذف الطلب بنجاح',textDirection: TextDirection.rtl,),
                backgroundColor: Colors.green,
              ),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('حدث خطأ أثناء الحذف: ',textDirection: TextDirection.rtl,),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        borderRadius: BorderRadius.circular(Dimensions.radiusM),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.spaceS,
              vertical: Dimensions.spaceS,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              border: Border.all(color: color.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(Dimensions.radiusM),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(icon, color: color, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}