// lib/presentation/Screens/my_requests_page.dart
import 'package:flutter/material.dart';
import 'package:hayah/Widgets/requestsCard/my_requests_card.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';
import '../../Widgets/empty_request_view.dart';
import '../../Widgets/requestsCard/request_card.dart';

// في MyRequestsPage
class MyRequestsPage extends StatefulWidget {
  const MyRequestsPage({super.key});

  @override
  State<MyRequestsPage> createState() => _MyRequestsPageState();
}

class _MyRequestsPageState extends State<MyRequestsPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // ⚠ مهم علشان الـ Stream يفضل شغال

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final current = Supabase.instance.client.auth.currentUser;
    if (current == null) {
      return const Center(child: Text('يجب تسجيل الدخول'));
    }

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
        initialData: prov.myRequests, // 💡 <--- السطر دا هو الحل
        builder: (context, snap) {
          // 🔽 تعديل لوجيك التحميل ليعمل مع initialData
          final requests =
              snap.data ?? []; // خد الداتا من الـ stream أو الـ initialData

          if (snap.connectionState == ConnectionState.waiting &&
              requests.isEmpty) {
            // لو مفيش أي داتا خالص (لا مبدئية ولا من الـ stream) أظهر تحميل
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            print('⚠ خطأ في StreamBuilder: ${snap.error}');
            return Center(child: Text('خطأ: ${snap.error}'));
          }

          print(
            '✅ جلب ${requests.length} طلبات في MyRequestsPage لـ ${current.id}',
          );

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
                return MyRequestCard(
                  request: req,
                ).animate().fade(duration: 300.ms).slideY(begin: 0.2, end: 0);
              },
            ),
          );
        },
      ),
    );
  }
}
