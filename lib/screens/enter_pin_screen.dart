import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../main.dart';
import '../services/secure_storage_service.dart';
import 'home_screen.dart';
import 'forgot_pin_screen.dart';

class EnterPinScreen extends StatefulWidget {
  const EnterPinScreen({super.key});

  @override
  State<EnterPinScreen> createState() =>
      _EnterPinScreenState();
}

class _EnterPinScreenState extends State<EnterPinScreen> {
  final TextEditingController pinController =
  TextEditingController();

  final LocalAuthentication auth = LocalAuthentication();

  bool biometricEnabled = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadBiometric();
  }

  Future<void> loadBiometric() async {
    final enabled =
    await SecureStorageService.getBiometric();

    if (!mounted) return;

    setState(() {
      biometricEnabled = enabled;
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> verifyPin() async {
    final pin = pinController.text.trim();

    if (!RegExp(r'^[0-9]{4}$').hasMatch(pin)) {
      showMessage('Please enter your 4-digit PIN.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final isCorrect =
      await SecureStorageService.verifyPin(pin);

      if (!mounted) return;

      if (isCorrect) {
        openVault();
      } else {
        showMessage('Incorrect PIN. Try again.');
        pinController.clear();
      }
    } catch (e) {
      showMessage('Something went wrong. Try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> authenticateWithBiometric() async {
    try {
      final supported = await auth.isDeviceSupported();
      final available = await auth.getAvailableBiometrics();

      if (!supported || available.isEmpty) {
        showMessage('Biometric authentication is unavailable.');
        return;
      }

      final authenticated = await auth.authenticate(
        localizedReason: 'Authenticate to unlock Secure Vault',
      );

      if (authenticated && mounted) {
        openVault();
      }
    } catch (e) {
      showMessage('Biometric authentication failed.');
    }
  }

  void openVault() {
    SecureVaultAppState.markUnlocked();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeScreen(),
      ),
          (route) => false,
    );
  }

  void openForgotPin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ForgotPinScreen(),
      ),
    );
  }

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightPink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_rounded,
                size: 75,
                color: purple,
              ),

              const SizedBox(height: 25),

              Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: purple,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Enter your PIN to unlock your vault.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'Enter 4-digit PIN',
                  counterText: '',
                  filled: true,
                  fillColor: lightPurple,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : verifyPin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                      : const Text('Unlock Vault'),
                ),
              ),

              if (biometricEnabled) ...[
                const SizedBox(height: 15),

                TextButton.icon(
                  onPressed: authenticateWithBiometric,
                  icon: Icon(
                    Icons.fingerprint,
                    color: purple,
                    size: 28,
                  ),
                  label: Text(
                    'Unlock with Biometrics',
                    style: TextStyle(color: purple),
                  ),
                ),
              ],

              const SizedBox(height: 15),

              TextButton(
                onPressed: openForgotPin,
                child: Text(
                  'Forgot PIN?',
                  style: TextStyle(
                    color: purple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}