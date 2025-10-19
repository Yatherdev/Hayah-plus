import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/regection_word_widget.dart';
import '../../Widgets/thanks_word_widget.dart';

class RequestCard extends StatelessWidget {
  final RequestModel request;
  const RequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(request.status);
    final statusText = _statusText(request.status);
    final formattedDate = _formatDate(request.timestamp);
    final address =
        '${request.fromGovernorate} - ${request.fromCenter} - ${request.fromVillage}';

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
          _HeaderBar(color: color, date: formattedDate, statusText: statusText),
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

                            children: [

                            _InfoText(label: "الإســم", value: request.fromName),
                            _InfoText(label: "الموقع", value: address.isEmpty ? 'غير متوفر' : address,),
                            _InfoText(label: "فصيلة الدم المطلوبه", value: request.bloodType, valueColor: Colors.red,),
                          ],),
                          SizedBox(width: Dimensions.spaceS),

                          Stack(
                            children: [
                              CircleAvatar(
                                radius: Dimensions.sizedBoxH32,
                                backgroundImage: const AssetImage('Assets/images/person.webp') as ImageProvider,
                              ),
                            ],
                          ),

                        ],
                      ),
                      SizedBox(height: Dimensions.spaceS),
                      _Actions(request: request),
                      if (request.status == 'accepted')
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: ThankYouWidget(),
                        ),
                      if (request.status == 'rejected')
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: RejectionWordWidget(),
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
  final String date;
  final String statusText;

  const _HeaderBar({
    required this.color,
    required this.date,
    required this.statusText,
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
          Text("تاريخ الطلب : $date",
              style: _headerStyle, textDirection: TextDirection.rtl),
          Text("الحالة : $statusText", style: _headerStyle),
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
  const _Actions({required this.request});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RequestProvider>(context, listen: false);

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
          onTap: () => _call(request.fromPhone),
        ),
      ]
          : [
        _ActionButton(
          icon: Icons.phone,
          label: 'اتصال',
          color: Colors.blue,
          onTap: () => _call(request.fromPhone),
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
      builder: (_) => AlertDialog(
        title: const Text('تأكيد الحذف', textDirection: TextDirection.rtl),
        content: const Text('هل أنت متأكد من حذف هذا الطلب؟', textDirection: TextDirection.rtl),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              prov.deleteRequest(id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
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