import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hayah/Utils/dimensions.dart';
import 'package:hayah/presentation/Screens/privacy_policy_page.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Model/user_model.dart';
import '../Provider/app_provider.dart';
import '../Provider/drawer_provider.dart';
import '../Services/auth_services.dart';
import '../presentation/Auth/login_page.dart';
import '../presentation/Screens/aboutapp_page.dart';
import '../presentation/Screens/main_layout.dart';
import 'custom_drawer_tile_widget.dart';
import 'Dialogs/custom_exit_dialog.dart'; // Import MainLayout

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  UserData? userData;

  @override
  void initState() {
    super.initState();
    _getUserName();
  }

  Future<void> _getUserName() async {
    UserData? user = await AuthService().getCurrentUserProfile();
    setState(() {
      userData = user;
    });
  }


  @override
  Widget build(BuildContext context) {
    final appProv = Provider.of<AppProvider>(context, listen: false);
    final drawerProv = Provider.of<DrawerProvider>(context);

    return WillPopScope(
      onWillPop: () async {
        if (drawerProv.isOpen) {
          // Navigate to MainLayout when back button is pressed
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const MainLayout(),
            ),
                (route) => false,
          );
          return false; // Prevent default back button behavior
        }
        return true; // Allow default back button behavior if drawer is closed
      },
      child: GestureDetector(
        onHorizontalDragUpdate: (details) {
          // Detect swipe to the left to close the drawer
          if (details.delta.dx < -6) { // Adjust sensitivity as needed
            drawerProv.close();
          }
        },
        child: AnimatedOpacity(
          opacity: drawerProv.isOpen ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 400),
          child: SafeArea(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                width: Dimensions.containerDrawer,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.red.shade900.withOpacity(0.9),
                      Colors.red.shade800.withOpacity(0.7),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(2, 0),
                    ),
                  ],
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
                        horizontal: 16,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                              image: DecorationImage(
                                image: const AssetImage('Assets/Images/person.png') as ImageProvider,
                                fit: BoxFit.cover,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: 600.ms).scale(delay: 200.ms),
                          const SizedBox(height: 12),
                          Text(
                            '${userData?.firstName ?? ''} ${userData?.secondName ?? ''}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ).animate().fadeIn(duration: 600.ms, delay: 300.ms),
                          const SizedBox(height: 4),
                          Text(
                            userData?.phone ?? '',
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ).animate().fadeIn(duration: 600.ms, delay: 400.ms),
                        ],
                      ),
                    ),
                    const Divider(color: Colors.white24, thickness: 1),
                    // Menu items
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        children: [
                          CustomDrawerTile(
                            icon: Icons.search_rounded,
                            label: 'البحث',
                            onTap: () => appProv.setIndex(2),
                            index: 2,
                            drawerProv: drawerProv,
                          ),
                          CustomDrawerTile(
                            icon: Icons.favorite_rounded,
                            label: 'طلبات التبرع',
                            onTap: () => appProv.setIndex(0),
                            index: 0,
                            drawerProv: drawerProv,
                          ),
                          CustomDrawerTile(
                            icon: Icons.send_rounded,
                            label: 'طلباتي',
                            onTap: () => appProv.setIndex(1),
                            index: 1,
                            drawerProv: drawerProv,
                          ),
                          CustomDrawerTile(
                            icon: Icons.person_rounded,
                            label: 'الملف الشخصي',
                            onTap: () => appProv.setIndex(4),
                            index: 4,
                            drawerProv: drawerProv,
                          ),
                          CustomDrawerTile(
                            icon: Icons.privacy_tip,
                            label: 'سياسه الخصوصيه',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const PrivacyPolicyPage(),
                                ),
                              );
                              drawerProv.close();
                            },
                            index: 6,
                            drawerProv: drawerProv,
                          ),

                          CustomDrawerTile(
                            icon: Icons.info_rounded,
                            label: 'عن التطبيق',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AboutAppPage(),
                                ),
                              );
                              drawerProv.close();
                            },
                            index: 5,
                            drawerProv: drawerProv,
                          ),

                        ],
                      ),
                    ),
                    const Divider(color: Colors.white24, thickness: 1),
                    // Logout button
                    CustomDrawerTile(
                      icon: Icons.logout_rounded,
                      label: 'تسجيل الخروج',
                      onTap: () async {
                        // اقفل الدروج أولاً (اختياري)
                        drawerProv.close();

                        // اعرض الديالوچ فوق نفس الصفحة (نفس الـScaffold)
                        final confirmed = await showDialog<bool>(
                          context: context,
                          barrierDismissible: false,               // ما يتقفلش بالضغط خارجاً
                          barrierColor: Colors.black54,            // نفس النايلون لكن فوق نفس الصفحة
                          builder: (_) => const CustomExitDialog(  // نفس الويجت بتاعك
                            // ممكن تخليه قابل لتمرير نصوص لو حبيت
                          ),
                        ) ?? false;

                        if (!confirmed) {
                          // المستخدم ضغط "إلغاء" -> ولا حاجة تتعمل
                          return;
                        }

                        // هنا فقط لو اختار "خروج"
                        try {
                          await Supabase.instance.client.auth.signOut();
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'تم تسجيل الخروج بنجاح',
                                textDirection: TextDirection.rtl,
                              ),
                            ),
                          );

                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const LoginScreen()), // غيّرها لصفحة الدخول عندك
                                (route) => false,
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('خطأ أثناء تسجيل الخروج')),
                          );
                        }
                      },
                      index: 6,
                      drawerProv: drawerProv,
                      isLogout: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ).animate().slideX(
          begin: drawerProv.isOpen ? 0.0 : -2.0,
          end: drawerProv.isOpen ? 0.0 : -2.0,
          duration: 600.ms,
          curve: Curves.easeInOutCubic,
        ),
      ),
    );
  }
}
