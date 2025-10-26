import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hayah/presentation/Auth/create_new_password.dart';
import 'package:hayah/presentation/splash/splash_page.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart'; // ✅ مكتبة App Links الجديدة
import 'package:intl/date_symbol_data_local.dart'; // ✅ عشان نهيأ اللغة العربية

import 'Provider/app_provider.dart';
import 'Provider/drawer_provider.dart';
import 'Provider/requests_provider.dart';
import 'Provider/search_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ تهيئة Locale العربي لتنسيق التاريخ
  await initializeDateFormatting('ar', null);

  // ✅ تهيئة Supabase
  await Supabase.initialize(
    url: 'https://ncbldoomeygxtyvwvldb.supabase.co',
    anonKey:
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5jYmxkb29tZXlneHR5dnd2bGRiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA1NTQzNTksImV4cCI6MjA3NjEzMDM1OX0.eZ0S8HiO1BD1x4d8uQDAef8UCn70lcZSBpENi0Ipknc',
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    // ✅ أول رابط فتح التطبيق
    final initialLink = await _appLinks.getInitialLink();
    if (initialLink != null) {
      _handleLink(initialLink);
    }

    // ✅ روابط أثناء تشغيل التطبيق
    _appLinks.uriLinkStream.listen((uri) {
      _handleLink(uri);
    });
  }

  void _handleLink(Uri uri) {
    debugPrint('🔗 تم استقبال الرابط: $uri');

    // تحقق من أنه رابط Supabase reset password
    if (uri.host == 'ncbldoomeygxtyvwvldb.supabase.co' &&
        uri.path == '/auth/v1/callback' &&
        uri.queryParameters['type'] == 'recovery') {

      final token = uri.queryParameters['token'];
      debugPrint('توكن Supabase: $token');

      if (token != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CreateNewPasswordPage(
              email: '',
              accessToken: token,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppProvider()..loadGovernoratesFromAsset(),
        ),
        ChangeNotifierProvider(create: (_) => RequestProvider()),
        ChangeNotifierProvider(create: (_) => DrawerProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(360, 800),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Hayah +',
            theme: ThemeData(primarySwatch: Colors.red, useMaterial3: false),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}