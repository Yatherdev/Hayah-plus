import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/empty_request_view.dart';
import '../../Widgets/request_card.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';


class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      return const Center(child: Text('يجب تسجيل الدخول'));
    }

    final provider = Provider.of<RequestProvider>(context, listen: false);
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
        child: StreamBuilder<List<RequestModel>>(
          stream: provider.getRequestsToMeStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('خطأ: ${snapshot.error}'));
            }

            final requests = snapshot.data ?? [];
            if (requests.isEmpty) return const EmptyRequestsView();

            return ListView.builder(
              padding: EdgeInsets.all(Dimensions.spaceM),
              itemCount: requests.length,
              itemBuilder: (context, i) => RequestCard(request: requests[i]),
            );
          },
        ),
      ),
    );
  }
}