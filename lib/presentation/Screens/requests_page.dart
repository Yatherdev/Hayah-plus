import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../Model/requests_model.dart';
import '../../Provider/requests_provider.dart';
import '../../Utils/dimentions.dart';
import '../../Widgets/empty_request_view.dart';
import '../../Widgets/request_card.dart';
import '../../Widgets/custom_exit_dialog.dart';


class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      return const Center(child: Text('يجب تسجيل الدخول'));
    }

    final provider = Provider.of<RequestProvider>(context, listen: false);

    return WillPopScope(
      onWillPop: () async => await _onExit(context),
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

  Future<bool> _onExit(BuildContext context) async {
    if (Navigator.canPop(context)) return true;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => const CustomExitDialog(),
    );
    return confirm ?? false;
  }
}