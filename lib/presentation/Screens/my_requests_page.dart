// lib/presentation/Screens/my_requests_page.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Utils/custom_color.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';
import '../../Widgets/empty_request_view.dart';
import '../../Widgets/request_card.dart';

class MyRequestsPage extends StatelessWidget {
  const MyRequestsPage({super.key});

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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (!didPop) {
          bool canPop = await _onWillPop();
          if (canPop && context.mounted) {
            Navigator.pop(context);
          }
        }
      },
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
            return const Center(child: EmptyRequestsView());
          }

          return Directionality(
            textDirection: TextDirection.rtl,
            child: ListView.builder(
              padding: EdgeInsets.all(Dimensions.spaceS),
              itemCount: requests.length,
              itemBuilder: (context, idx) {
                final req = requests[idx];
                return RequestCard(request: req, isIncoming: false)
                    .animate()
                    .fade(duration: 300.ms)
                    .slideY(begin: 0.2, end: 0);
              },
            ),
          );
        },
      ),
    );
  }
}