import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Services/update_servieces.dart';
import '../../Services/notification_service.dart';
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
import 'notifications_page.dart';
import '../../Provider/app_provider.dart';
import '../../Provider/drawer_provider.dart';
import '../../Provider/notifications_provider.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool _updateChecked = false;
  bool _notificationPermissionChecked = false;

  @override
  void initState() {
    super.initState();
    _checkForUpdates();
    _checkNotificationPermission();
    // لو التطبيق اتفتح من إشعار — نوجّه للتبويب المناسب
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().consumeLaunchPayload();
    });
  }

  Future<void> _checkNotificationPermission() async {
    if (_notificationPermissionChecked) return;
    
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final hasAskedBefore = prefs.getBool('notification_permission_asked') ?? false;

    if (!hasAskedBefore) {
      _notificationPermissionChecked = true;
      final shouldEnable = await NotificationService.showPermissionDialog(context);
      
      if (shouldEnable) {
        await NotificationService().initialize();
        await prefs.setBool('notification_permission_asked', true);
        await prefs.setBool('notifications_enabled', true);
        await NotificationService().syncNow();
      } else {
        await prefs.setBool('notification_permission_asked', true);
        await prefs.setBool('notifications_enabled', false);
      }
    }
  }

  Future<void> _checkForUpdates() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted || _updateChecked) return;

    final updateService = UpdateService();
    final latestVersion = await updateService.checkForUpdates();

    if (latestVersion != null && mounted) {
      final isMandatory = await updateService.isUpdateMandatory(latestVersion);
      final isAvailable = await updateService.isUpdateAvailable(latestVersion);

      if (isAvailable) {
        _updateChecked = true;
        if (!mounted) return;

        // ✅ استخدم الديالوج الموحد
        await showUpdateDialog(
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

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (drawerProv.isOpen) {
          drawerProv.close();
          return;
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
                    actions: [
                      Consumer<NotificationsProvider>(
                        builder: (context, notifProvider, _) {
                          final unreadCount = notifProvider.unreadCount;
                          return Stack(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.notifications_outlined),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const NotificationsPage(),
                                    ),
                                  );
                                },
                                tooltip: 'الإشعارات',
                              ),
                              if (unreadCount > 0)
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: Container(
                                    padding: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    constraints: BoxConstraints(
                                      minWidth: 18,
                                      minHeight: 18,
                                    ),
                                    child: Text(
                                      unreadCount > 9 ? '9+' : '$unreadCount',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  body: IndexedStack(
                    index: appProv.currentIndex,
                    children: const [
                      RequestsPage(),
                      MyRequestsPage(),
                      DonateSearchPage(),
                      BloodCompatibilityPage(),
                      ProfilePage(),
                    ],
                  ),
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