import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimensions.dart';
import '../Dialogs/custom_confirm_dialog.dart';
import 'request_action_button.dart';

class RequestActions extends StatelessWidget {
  final RequestModel request;
  final bool isIncoming;

  const RequestActions({
    super.key,
    required this.request,
    required this.isIncoming,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RequestProvider>(context, listen: false);
    final phone = isIncoming ? request.fromPhone : request.toPhone;

    if (isIncoming) {
      return request.status == 'pending'
          ? Row(
        children: [
          _buildCompactActionButton(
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
          SizedBox(width: Dimensions.spaceS),
          _buildCompactActionButton(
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
          SizedBox(width: Dimensions.spaceS),
          _buildCompactActionButton(
            icon: Icons.phone,
            label: 'اتصال',
            color: Colors.blue,
            onTap: () => _call(phone),
          ),
        ],
      )
          : _buildCompactActionButton(
        icon: Icons.phone,
        label: 'اتصال',
        color: Colors.blue,
        onTap: () => _call(phone),
      );
    } else {
      return _buildCompactActionButton(
        icon: Icons.phone,
        label: 'اتصال',
        color: Colors.blue,
        onTap: () => _call(phone),
      );
    }
  }

  Widget _buildCompactActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Container(
        height: 32.0,
        child: Material(
          borderRadius: BorderRadius.circular(Dimensions.radiusM),
          color: color,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Dimensions.radiusM),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: Dimensions.spaceS),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: Dimensions.iconSizeXS, color: Colors.white),
                  SizedBox(width: Dimensions.spaceXS),
                  Text(
                    label,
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
        ),
      ),
    );
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}