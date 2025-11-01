import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../Services/update_servieces.dart';
import '../../Widgets/Dialogs/app_dialog.dart';
import '../../Widgets/Dialogs/exit_dialog.dart';
import '../../Widgets/Dialogs/update_dialog.dart';
import '../../Widgets/custom_drawer.dart';
import '../../Widgets/custom_navbar.dart';
import 'donate_search_page.dart';
import 'requests_page.dart';
import 'my_requests_page.dart';
import 'profile_page.dart';
import 'blood_compatibility_page.dart';
import '../../Provider/app_provider.dart';
import '../../Provider/drawer_provider.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool _updateChecked = false;

  @override
  void initState() {
    super.initState();
    _checkForUpdates();
  }

  Future<void> _checkForUpdates() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted || _updateChecked) return;

    final updateService = UpdateService();
    final latestVersion = await updateService.checkForUpdates();

    if (latestVersion != null && mounted) {
      final isMandatory = updateService.isUpdateMandatory(latestVersion);
      final isAvailable = updateService.isUpdateAvailable(latestVersion);

      if (isAvailable) {
        _updateChecked = true;

        // ✅ استخدم الديالوج الموحد
        final res = await showUpdateDialog(
          context,
          releaseNotes: latestVersion.releaseNotes, // تأكد من الاسم الصحيح للحقل
          isMandatory: isMandatory,
          androidPackageId: 'com.ahmedyatherdev.hayah', // عدّل
          iosAppId: '123456789',                        // عدّل
        );

        // لو عايز تتصرف مع النتيجة:
        // if (res == DialogResult.confirmed) { ... }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appProv = Provider.of<AppProvider>(context);
    final drawerProv = Provider.of<DrawerProvider>(context);

    return WillPopScope(
      onWillPop: () async {
        if (drawerProv.isOpen) {
          drawerProv.close();
          return false;
        }

        // ✅ استخدم الديالوج الموحد للخروج
        final result = await showExitDialog(
          context,
          title: 'تأكيد الخروج',
          message: 'هل أنت متأكد أنك تريد الخروج من التطبيق؟',
        );

        if (result == DialogResult.confirmed) {
          SystemNavigator.pop();
        }
        return false; // نفس سلوكك السابق
      },
      child: Scaffold(
        body: Stack(
          children: [
            const CustomDrawer(),
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              transform: Matrix4.identity()
                ..translate(drawerProv.isOpen ? 270.0 : 0.0)
                ..scale(drawerProv.isOpen ? 0.92 : 1.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(drawerProv.isOpen ? 20 : 0),
                child: Scaffold(
                  appBar: AppBar(
                    title: Text(_titleForIndex(appProv.currentIndex)),
                    leading: IconButton(
                      icon: Icon(drawerProv.isOpen ? Icons.close : Icons.menu),
                      onPressed: () => drawerProv.toggle(),
                    ),
                  ),
                  body: [
                    const RequestsPage(),
                    const MyRequestsPage(),
                    const DonateSearchPage(),
                    const BloodCompatibilityPage(),
                    const ProfilePage(),
                  ][appProv.currentIndex],
                  bottomNavigationBar: CustomBottomNav(
                    currentIndex: appProv.currentIndex,
                    onTap: (index) {
                      appProv.setIndex(index);
                      if (drawerProv.isOpen) {
                        drawerProv.close();
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _titleForIndex(int i) {
    switch (i) {
      case 0:
        return 'طلبات التبرع';
      case 1:
        return 'طلباتى';
      case 2:
        return 'البحث';
      case 3:
        return 'توافق الدم';
      case 4:
        return 'الملف الشخصي';
      default:
        return '';
    }
  }
}