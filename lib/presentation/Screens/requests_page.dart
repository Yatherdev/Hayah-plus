import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/empty_request_view.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';
import '../../Widgets/requests_widgets/request_card.dart';

// في RequestsPage
class RequestsPage extends StatefulWidget {
  const RequestsPage({super.key});

  @override
  State<RequestsPage> createState() => _RequestsPageState();
}

class _RequestsPageState extends State<RequestsPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // ⚠ مهم علشان الـ Stream يفضل شغال

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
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
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Consumer<RequestProvider>(
          builder: (context, provider, child) {
            return StreamBuilder<List<RequestModel>>(
              stream: provider.getRequestsToMeStream(),
              initialData: provider.requestsToMe, // 💡 <--- السطر دا هو الحل
              builder: (context, snapshot) {
                // 🔽 تعديل لوجيك التحميل ليعمل مع initialData
                final requests =
                    snapshot.data ??
                    []; // خد الداتا من الـ stream أو الـ initialData

                if (snapshot.connectionState == ConnectionState.waiting &&
                    requests.isEmpty) {
                  // لو مفيش أي داتا خالص (لا مبدئية ولا من الـ stream) أظهر تحميل
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('خطأ: ${snapshot.error}'));
                }

                if (requests.isEmpty) return const EmptyRequestsView();

                return ListView.builder(
                  padding: EdgeInsets.all(Dimensions.spaceM),
                  itemCount: requests.length,
                  itemBuilder: (context, i) =>
                      IncomingRequestCard(request: requests[i]),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
