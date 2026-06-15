import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:versomarket/core/AppTheme.dart';
import 'package:versomarket/features/Cart/presentation/manager/CartBloc.dart';
import 'package:versomarket/features/Cart/presentation/manager/CartEvent.dart';
import 'package:versomarket/features/Order/presentation/manager/OrderBloc.dart';
import 'package:versomarket/features/Favorites/FavoritesStore.dart';
import 'package:versomarket/features/Registration/presintation/page/LoginPage.dart';
import 'core/util/common.dart';
import 'features/Onboarding/presintation/page/OnboardingPage.dart';
import 'features/Shell/MainShell.dart';
import 'injection_container.dart' as di;
import 'package:firebase_core/firebase_core.dart';
import 'package:versomarket/features/Auth/presentation/manager/AuthBloc.dart';
import 'package:versomarket/features/Auth/presentation/manager/AuthEvent.dart';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:versomarket/core/services/NotificationService.dart';
import 'package:versomarket/core/services/DeepLinkService.dart';
import 'package:versomarket/core/services/OutOfStockTracker.dart';

late String token;
late bool seenOnboarding;

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Lock to portrait mode
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Status bar style
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    // Initialize Firebase (uses google-services.json on Android automatically)
    await Firebase.initializeApp();

    // Global Flutter error handler
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    await di.init();

    // Initialize Notifications
    await di.sl<NotificationService>().initNotifications();

    token =
        await getCachedData(key: 'token', retrievedDataType: String, returnType: '') ??
            '';
            
    await FavoritesStore.instance.init();
    await OutOfStockTracker.instance.init();

    final prefs = await SharedPreferences.getInstance();
    seenOnboarding = prefs.getBool('seenOnboarding') ?? false;

    runApp(const MyApp());
  }, (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    debugPrint('=== UNCAUGHT ERROR ===\n$error\n$stack');
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Initialize Deep Links
    di.sl<DeepLinkService>().initDeepLinks(context);
  }

  @override
  void dispose() {
    di.sl<DeepLinkService>().dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget home;
    if (!seenOnboarding) {
      home = const OnboardingPage();
    } else if (token.isEmpty) {
      home = const LoginPage();
    } else {
      home = const MainShell();
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => di.sl<AuthBloc>()..add(CheckAuthEvent()),
        ),
        BlocProvider<CartBloc>(
          create: (_) => di.sl<CartBloc>()..add(LoadCartEvent()),
        ),
        BlocProvider<OrderBloc>(
          create: (_) => di.sl<OrderBloc>(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'VersoMarket',
        theme: AppTheme.lightTheme,
        locale: const Locale('ar'),
        home: home,
      ),
    );
  }
}
