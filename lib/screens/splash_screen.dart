import 'package:flutter/material.dart';
import '../main.dart';
import '../services/secure_storage_service.dart';
import 'onboarding_screen.dart';
import 'enter_pin_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkVault();
  }

  Future<void> checkVault() async {
    await Future.delayed(const Duration(seconds: 2));

    final bool pinExists = await SecureStorageService.hasPin();

    if (!mounted) return;

    if (pinExists) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const EnterPinScreen(),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                color: purple,
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.lock,
                color: Colors.white,
                size: 60,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Secure Vault',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text('Your Private Notes, Always Safe'),
            const SizedBox(height: 30),
            const CircularProgressIndicator(
              color: purple,
            ),
          ],
        ),
      ),
    );
  }
}