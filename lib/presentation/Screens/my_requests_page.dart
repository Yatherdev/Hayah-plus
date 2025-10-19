// lib/presentation/Screens/my_requests_page.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Model/custom_color.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/custom_exit_dialog.dart';

class MyRequestsPage extends StatelessWidget {
  const MyRequestsPage({super.key});

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    Future<bool> _onWillPop() async {
      bool canPop = Navigator.canPop(context);
      if (canPop) {
        return true;
      } else {
        bool? confirmExit = await showDialog<bool>(
          context: context,
          builder: (context) => const CustomExitDialog(),
        );
        return confirmExit ?? false;
      }
    }

    final current = Supabase.instance.client.auth.currentUser;
    if (current == null) {
      return const Center(child: Text('يجب تسجيل الدخول'));
    }

    final prov = Provider.of<RequestProvider>(context);
    return WillPopScope(
      onWillPop: _onWillPop,
      child: StreamBuilder<List<RequestModel>>(
        stream: prov.getMyRequestsStream(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            print('⚠ خطأ في StreamBuilder: ${snap.error}');
            return Center(child: Text('خطأ: ${snap.error}'));
          }
          final requests = snap.data ?? [];
          print('✅ جلب ${requests.length} طلبات في MyRequestsPage لـ ${current.id}');

          if (requests.isEmpty) {
            return const Center(child: Text('لا توجد طلبات حتى الآن'));
          }

          return Directionality(
            textDirection: TextDirection.rtl,
            child: ListView.builder(
              padding: EdgeInsets.all(Dimensions.spaceS),
              itemCount: requests.length,
              itemBuilder: (context, idx) {
                final req = requests[idx];
                final addr = '${req.toGovernorate} - ${req.toCenter} - ${req.toVillage}';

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
                      // الهيدر بار الجديد بنفس تصميم UserCardWidget
                      _HeaderBar(
                        bloodType: req.bloodType,
                        status: req.status,
                      ),
                      Padding(
                        padding: EdgeInsets.all(Dimensions.cardPadding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // معلومات الطلب
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        req.toName,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: Dimensions.fontLarge,
                                          color: Colors.red[800],
                                        ),
                                      ),
                                      Text(
                                        addr.isEmpty ? 'الموقع غير متوفر' : addr,
                                        style: TextStyle(
                                          fontSize: Dimensions.fontSmall,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                      Text(
                                        req.toPhone,
                                        style: TextStyle(
                                          fontSize: Dimensions.fontSmall,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: Dimensions.spaceS),
                                // دائرة فصيلة الدم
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

                            // الأزرار بناءً على الحالة
                            if (req.status == 'accepted')
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _call(req.toPhone),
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
                              ),

                            if (req.status == 'rejected')
                              const Center(
                                child: Text(
                                  'المتبرع رفض الطلب — غير متاح للتبرع الآن',
                                  style: TextStyle(color: Colors.red),
                                  textAlign: TextAlign.center,
                                ),
                              ),

                            // زر إضافي لحذف الطلب إذا لزم الأمر
                            if (req.status == 'pending' || req.status == 'rejected')
                              SizedBox(height: Dimensions.spaceS),

                            if (req.status == 'pending' || req.status == 'rejected')
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _confirmDelete(context, prov, req.id),
                                  icon: Icon(Icons.delete, size: Dimensions.buttonIconSize),
                                  label: const Text('حذف الطلب'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(vertical: Dimensions.spaceXS),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(Dimensions.radiusS),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fade(duration: 300.ms).slideY(begin: 0.2, end: 0);
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, RequestProvider prov, String id) async {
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

// الهيدر بار الجديد بنفس تصميم UserCardWidget
class _HeaderBar extends StatelessWidget {
  final String bloodType;
  final String status;

  const _HeaderBar({
    required this.bloodType,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    final statusText = _statusText(status);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.spaceS,
        vertical: Dimensions.spaceXS,
      ),
      decoration: BoxDecoration(
        color: color, // اللون يتغير حسب الحالة
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Dimensions.radiusL),
          topRight: Radius.circular(Dimensions.radiusL),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // فصيلة الدم في الجهة اليمنى
          Text(
              "فصيلة الدم : $bloodType",
              style: _headerStyle,
              textDirection: TextDirection.rtl
          ),
          // الحالة في الجهة اليسرى
          Text(
            "الحالة : $statusText",
            style: _headerStyle,
            textDirection: TextDirection.rtl,
          ),
        ],
      ),
    );
  }

  TextStyle get _headerStyle => TextStyle(
    color: Colors.white,
    fontSize: Dimensions.fontSmall,
    fontWeight: FontWeight.bold,
  );

  // تحديد لون الهيدر بار حسب الحالة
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
}