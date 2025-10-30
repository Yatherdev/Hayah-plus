import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Provider/profile_provider.dart';
import '../../Utils/dimensions.dart';
import '../../Widgets/Dialogs/custom_exit_dialog.dart';
import '../../Widgets/profile_widgets/profile_action_button.dart';
import '../../Widgets/profile_widgets/profile_header.dart';
import '../../Widgets/profile_widgets/profile_info_section.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});


  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ProfileProvider>(
      create: (_) => ProfileProvider(),
      child: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          // حالة اللودينج الأولاني
          if (provider.loading && provider.userData == null) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Colors.redAccent),
              ),
            );
          }

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: Colors.grey.shade100,
              body: RefreshIndicator(
                color: Colors.redAccent,
                onRefresh: () async => provider.refreshProfile(context),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(Dimensions.screenPadding),
                  child: Column(
                    children: [
                      ProfileHeader(userData: provider.userData),
                      SizedBox(height: Dimensions.sizedBoxH8),
                      ...ProfileInfoSection.buildInfoCards(
                        context: context,
                        provider: provider,
                      ),
                      SizedBox(height: Dimensions.sizedBoxH8),
                      ProfileActionButton(provider: provider),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}