import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/empty_request_view.dart';
import '../../Widgets/requests_widgets/my_requests_card.dart';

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


    final prov = Provider.of<RequestProvider>(context);
    return StreamBuilder<List<RequestModel>>(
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
          // Avoid noisy logging in release
          return Center(child: Text('خطأ: ${snap.error}'));
        }


        if (requests.isEmpty) {
          return const Center(child: EmptyRequestsView());
        }

        // تجميع الطلبات حسب الاحتياج (need_id) — طلب واحد = كود واحد
        // لكل مجموعة مهما كان عدد المتبرعين
        final groups = <String, List<RequestModel>>{};
        for (final r in requests) {
          final key = r.needId ?? r.id;
          groups.putIfAbsent(key, () => []).add(r);
        }
        final needs = groups.values.toList()
          ..sort((a, b) => b.first.timestamp.compareTo(a.first.timestamp));

        return Directionality(
          textDirection: TextDirection.rtl,
          child: ListView.builder(
            padding: EdgeInsets.all(Dimensions.spaceS),
            itemCount: needs.length,
            itemBuilder: (context, idx) {
              final group = needs[idx];
              // الممثل: أحدث طلب في المجموعة لعرض-data
              final rep = group.reduce((a, b) =>
                  a.timestamp.isAfter(b.timestamp) ? a : b);
              return MyRequestCard(
                request: rep,
                donorCount: group.length,
              ).animate().fade(duration: 300.ms).slideY(begin: 0.2, end: 0);
            },
          ),
        );
      },
    );
  }
}
