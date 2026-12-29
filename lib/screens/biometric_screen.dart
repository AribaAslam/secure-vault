import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../main.dart';
import '../services/secure_storage_service.dart';
import 'home_screen.dart';

class BiometricScreen extends StatefulWidget {
  const BiometricScreen({super.key});

  @override
  State<BiometricScreen> createState() => _BiometricScreenState();
}

class _BiometricScreenState extends State<BiometricScreen> {
  final LocalAuthentication auth = LocalAuthentication();

  bool isLoading = false;

  Future<void> enableBiometric() async {
    setState(() {
      isLoading = true;
    });

    try {
      final bool supported = await auth.isDeviceSupported();
      final List<BiometricType> available =
      await auth.getAvailableBiometrics();

      if (!supported || available.isEmpty) {
        await SecureStorageService.saveBiometric(false);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Biometric authentication is not available. You can use your PIN.',
            ),
          ),
        );

        goToHome();
        return;
      }

      final authenticated = await auth.authenticate(
        localizedReason: 'Authenticate to continue',
      );

      if (authenticated) {
        await SecureStorageService.saveBiometric(true);

        if (!mounted) return;
        goToHome();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Biometric setup failed. You can skip for now.'),
        ),
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> skipBiometric() async {
    await SecureStorageService.saveBiometric(false);
    if (!mounted) return;
    goToHome();
  }

  void goToHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biometric Lock')),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Step 3 of 3',
              style: TextStyle(color: purple),
            ),
            const SizedBox(height: 25),
            const Icon(
              Icons.fingerprint,
              size: 120,
              color: purple,
            ),
            const SizedBox(height: 25),
            const Text(
              'Unlock Faster',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Use your device biometrics for convenient vault access.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : enableBiometric,
                child: isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text('Enable Biometric'),
              ),
            ),
            TextButton(
              onPressed: isLoading ? null : skipBiometric,
              child: const Text('Skip for now'),
            ),
          ],
        ),
      ),
    );
  }
}