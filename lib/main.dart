import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hayah/presentation/Auth/create_new_password.dart';
import 'package:hayah/presentation/splash/splash_page.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart'; // ✅ مكتبة App Links الجديدة
import 'package:intl/date_symbol_data_local.dart'; // ✅ عشان نهيأ اللغة العربية
import 'Utils/app_theme.dart';
import 'Services/crash_report_service.dart';
import 'Services/notification_service.dart';
import 'Provider/app_provider.dart';
import 'Provider/drawer_provider.dart';
import 'Provider/profile_provider.dart';
import 'Provider/requests_provider.dart';
import 'Provider/search_provider.dart';
import 'Provider/notifications_provider.dart';

void main() {
  // كل التهيئة و runApp جوه نفس الـ zone عشان مفيش zone mismatch
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.dumpErrorToConsole(details);
      CrashReportService.report(
        details.exceptionAsString(),
        stack: details.stack?.toString(),
      );
    };

    await initializeDateFormatting('ar', null);

    await Supabase.initialize(
      url: 'https://ncbldoomeygxtyvwvldb.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5jYmxkb29tZXlneHR5dnd2bGRiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA1NTQzNTksImV4cCI6MjA3NjEzMDM1OX0.eZ0S8HiO1BD1x4d8uQDAef8UCn70lcZSBpENi0Ipknc',
      authOptions: const FlutterAuthClientOptions(
        detectSessionInUri: false,
      ),
    );

    // تهيئة خدمة الإشعارات (بدون طلب الأذونات هنا)
    // سيتم طلب الأذونات من MainLayout بعد عرض الديالوج للمستخدم
    try {
      await NotificationService().initialize();
    } catch (e) {
      debugPrint('⚠️ Error initializing notifications: $e');
    }

    runApp(const MyApp());
  }, (error, stack) {
    debugPrint('Uncaught zone error: $error');
    CrashReportService.reportZoneError(error, stack);
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

// Global navigator key للوصول من أي مكان
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final AppLinks _appLinks;
  StreamSubscription<AuthState>? _authSubscription;
  bool _passwordRouteOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initDeepLinks();
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((state) {
      if (state.event == AuthChangeEvent.passwordRecovery) {
        _openCreatePassword(
          email: state.session?.user.email ?? '',
        );
      }
      if (state.session != null) {
        NotificationService().syncNow();
        NotificationService().startForegroundSync();
      } else {
        NotificationService().stopForegroundSync();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        Supabase.instance.client.auth.currentSession != null) {
      NotificationService().syncNow();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSubscription?.cancel();
    NotificationService().stopForegroundSync();
    super.dispose();
  }

  Future<void> _initDeepLinks() async {
    try {
      _appLinks = AppLinks();

      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        // انتظر حتى يكون التطبيق جاهزاً
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _handleLink(initialLink);
        });
      }

      _appLinks.uriLinkStream.listen((uri) {
        _handleLink(uri);
      }, onError: (e, _) {
        debugPrint('AppLinks stream error: $e');
      });
    } catch (e) {
      debugPrint('AppLinks init failed: $e');
    }
  }

  bool _isAuthCallback(Uri uri) {
    if (uri.scheme == 'hayah' && uri.host == 'auth-callback') return true;
    return uri.host.contains('supabase.co') &&
        (uri.path.contains('/auth/v1/callback') || uri.path.contains('/callback'));
  }

  Map<String, String> _linkParams(Uri uri) {
    final params = Map<String, String>.from(uri.queryParameters);
    if (uri.fragment.isNotEmpty) {
      try {
        params.addAll(Uri.splitQueryString(uri.fragment));
      } catch (e) {
        debugPrint('Error parsing deep link fragment: $e');
      }
    }
    return params;
  }

  void _openCreatePassword({
    required String email,
    String? code,
    String? refreshToken,
  }) {
    if (_passwordRouteOpen) return;
    final nav = navigatorKey.currentState;
    if (nav == null) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _openCreatePassword(email: email, code: code, refreshToken: refreshToken);
      });
      return;
    }
    _passwordRouteOpen = true;
    nav.push(
      MaterialPageRoute(
        builder: (_) => CreateNewPasswordPage(
          email: email,
          authCode: code,
          refreshToken: refreshToken,
        ),
      ),
    ).whenComplete(() => _passwordRouteOpen = false);
  }

  Future<void> _handleLink(Uri uri) async {
    try {
      // لا نسجل الـ URI كاملاً — ممكن يحتوي auth codes أو tokens
      debugPrint('Deep link received: ${uri.scheme}://${uri.host}${uri.path}');
      if (!_isAuthCallback(uri)) return;

      final params = _linkParams(uri);
      final code = params['code'];
      final refreshToken = params['refresh_token'];
      final email = params['email'] ?? '';

      if (code != null && code.isNotEmpty) {
        await Supabase.instance.client.auth.exchangeCodeForSession(code);
        return;
      }

      if (refreshToken != null && refreshToken.isNotEmpty) {
        await Supabase.instance.client.auth.setSession(refreshToken);
      }

      if (params['type'] == 'recovery') {
        _openCreatePassword(
          email: email,
          refreshToken: null,
        );
      }
    } catch (e) {
      debugPrint('Error handling deep link: $e');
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
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(360, 800),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}