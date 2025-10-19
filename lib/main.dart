import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hayah/presentation/splash/splash_page.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Supabase import
import 'Provider/app_provider.dart';
import 'Provider/drawer_provider.dart';
import 'Provider/requests_provider.dart';
import 'Provider/search_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Supabase
  await Supabase.initialize(
    url: 'https://ncbldoomeygxtyvwvldb.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5jYmxkb29tZXlneHR5dnd2bGRiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA1NTQzNTksImV4cCI6MjA3NjEzMDM1OX0.eZ0S8HiO1BD1x4d8uQDAef8UCn70lcZSBpENi0Ipknc',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
