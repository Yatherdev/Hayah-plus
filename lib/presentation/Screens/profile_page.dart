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

  Future<bool> _handleWillPop(
      BuildContext context,
      ProfileProvider provider,
      ) async {
    if (!provider.editMode) return true;

    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (_) => const CustomExitDialog(),
    );

    return shouldPop ?? false;
  }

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

          return WillPopScope(
            onWillPop: () => _handleWillPop(context, provider),
            child: Directionality(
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
            ),
          );
        },
      ),
    );
  }
}