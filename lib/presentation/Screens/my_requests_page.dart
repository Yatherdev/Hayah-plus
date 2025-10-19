// lib/presentation/Screens/my_requests_page.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ✅ استبدال Firebase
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

    // ✅ جلب المستخدم الحالي من Supabase بدلاً من FirebaseAuth
    final current = Supabase.instance.client.auth.currentUser;
    if (current == null) {
      return const Center(child: Text('يجب تسجيل الدخول'));
    }

    final prov = Provider.of<RequestProvider>(context);
    return WillPopScope(
      onWillPop: _onWillPop,
      child: StreamBuilder<List<RequestModel>>(
        stream: prov.getMyRequestsStream(), // ✅ لازم يكون متعدل في RequestProvider ليستخدم Supabase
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

          return ListView.builder(
            padding: EdgeInsets.all(Dimensions.spaceS),
            itemCount: requests.length,
            itemBuilder: (context, idx) {
              final req = requests[idx];
              final addr =
                  '${req.toGovernorate} - ${req.toCenter} - ${req.toVillage}';

              return Card(
                margin: EdgeInsets.symmetric(vertical: Dimensions.spaceXS),
                child: Padding(
                  padding: EdgeInsets.all(Dimensions.cardPadding),
                  child: Column(
                    textDirection: TextDirection.rtl,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        textDirection: TextDirection.rtl,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            textDirection: TextDirection.rtl,
                            children: [
                              Container(
                                padding: EdgeInsets.all(Dimensions.spaceM),
                                decoration: BoxDecoration(
                                  color: CustomColors.darkRed,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: CustomColors.darkRed,
                                      blurRadius: Dimensions.radiusS,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  req.bloodType,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: Dimensions.fontLarge,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(width: Dimensions.spaceS),
                              Column(
                                textDirection: TextDirection.rtl,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    req.toName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: Dimensions.fontMedium,
                                    ),
                                  ),
                                  Text(req.toPhone,
                                      style: TextStyle(
                                          fontSize: Dimensions.fontSmall)),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            margin: EdgeInsets.all(Dimensions.spaceXXS),
                            padding: EdgeInsets.all(Dimensions.spaceXS),
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.circular(Dimensions.radiusXL),
                              color: req.status == 'pending'
                                  ? Colors.amber.withOpacity(.2)
                                  : req.status == 'accepted'
                                  ? Colors.green.withOpacity(.2)
                                  : Colors.red.withOpacity(.2),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  req.status == 'pending'
                                      ? 'قيد الانتظار'
                                      : req.status == 'accepted'
                                      ? 'تم القبول'
                                      : 'تم الرفض',
                                  style: TextStyle(
                                    color: req.status == 'accepted'
                                        ? Colors.green
                                        : req.status == 'rejected'
                                        ? Colors.red
                                        : Colors.orange,
                                    fontWeight: FontWeight.bold,
                                    fontSize: Dimensions.fontSmall,
                                  ),
                                ),
                                SizedBox(width: Dimensions.spaceXS),
                                Icon(
                                  req.status == 'pending'
                                      ? FontAwesomeIcons.solidClock
                                      : req.status == 'accepted'
                                      ? FontAwesomeIcons.circleCheck
                                      : FontAwesomeIcons.circleXmark,
                                  color: req.status == 'pending'
                                      ? Colors.amber
                                      : req.status == 'accepted'
                                      ? Colors.green
                                      : Colors.red,
                                  size: Dimensions.iconM,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(right: Dimensions.spaceXXXL),
                        child: Text(
                          addr.isEmpty ? 'الموقع غير متوفر' : addr,
                          style:
                          TextStyle(fontSize: Dimensions.fontSmall),
                        ),
                      ),
                      SizedBox(height: Dimensions.spaceXS),
                      if (req.status == 'accepted')
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _call(req.toPhone),
                            icon: const Icon(Icons.phone),
                            label: const Text(
                              'إتصل بالمتبرع',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: EdgeInsets.symmetric(
                                  vertical: Dimensions.spaceXS),
                            ),
                          ),
                        ),
                      if (req.status == 'rejected')
                        const Center(
                          child: Text(
                            'المتبرع رفض الطلب — غير متاح للتبرع الآن',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                    ],
                  ),
                ),
              ).animate().fade(duration: 300.ms).slideY(begin: 0.2, end: 0);
            },
          );
        },
      ),
    );
  }
}