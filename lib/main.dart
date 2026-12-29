import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/enter_pin_screen.dart';
import 'services/secure_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SecureVaultApp());
}

const purple = Color(0xFF795581);
const lightPink = Color(0xFFFFF9FC);
const lightPurple = Color(0xFFF2EAF4);

final GlobalKey<NavigatorState> navigatorKey =
GlobalKey<NavigatorState>();

class SecureVaultApp extends StatefulWidget {
  const SecureVaultApp({super.key});

  @override
  State<SecureVaultApp> createState() =>
      SecureVaultAppState();
}

class SecureVaultAppState extends State<SecureVaultApp>
    with WidgetsBindingObserver {

  static bool isLockScreenOpen = false;

  DateTime? backgroundTime;

  static void markUnlocked() {
    isLockScreenOpen = false;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      backgroundTime ??= DateTime.now();
    }

    if (state == AppLifecycleState.resumed) {
      checkAutoLock();
    }
  }

  Future<void> checkAutoLock() async {
    final time = backgroundTime;
    backgroundTime = null;

    if (time == null || isLockScreenOpen) return;

    final hasPin = await SecureStorageService.hasPin();

    if (!hasPin) return;

    final prefs = await SharedPreferences.getInstance();

    final selectedTime =
        prefs.getString('auto_lock_time') ?? '1 minute';

    bool shouldLock = false;

    final elapsed = DateTime.now().difference(time);

    switch (selectedTime) {
      case 'Immediately':
        shouldLock = true;
        break;

      case '1 minute':
        shouldLock = elapsed.inSeconds >= 60;
        break;

      case '5 minutes':
        shouldLock = elapsed.inMinutes >= 5;
        break;

      case '15 minutes':
        shouldLock = elapsed.inMinutes >= 15;
        break;

      case 'Never':
        shouldLock = false;
        break;
    }

    if (shouldLock && mounted) {
      final navigator = navigatorKey.currentState;

      if (navigator == null) return;

      isLockScreenOpen = true;

      navigator.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const EnterPinScreen(),
        ),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Secure Vault',
      theme: ThemeData(
        scaffoldBackgroundColor: lightPink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: lightPink,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: purple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}