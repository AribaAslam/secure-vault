import 'package:flutter/material.dart';

import '../main.dart';
import '../services/secure_storage_service.dart';

class ForgotPinScreen extends StatefulWidget {
  const ForgotPinScreen({super.key});

  @override
  State<ForgotPinScreen> createState() =>
      _ForgotPinScreenState();
}

class _ForgotPinScreenState extends State<ForgotPinScreen> {
  final recoveryController = TextEditingController();
  final newPinController = TextEditingController();
  final confirmPinController = TextEditingController();

  bool isLoading = false;
  bool isRecoveryVerified = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> verifyRecovery() async {
    final key = recoveryController.text.trim();

    if (key.isEmpty) {
      showMessage('Please enter your recovery key.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final isValid =
      await SecureStorageService.verifyRecoveryKey(key);

      if (!mounted) return;

      if (isValid) {
        setState(() {
          isRecoveryVerified = true;
        });
      } else {
        showMessage('Invalid recovery key. Try again.');
      }
    } catch (e) {
      showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> resetPin() async {
    final newPin = newPinController.text.trim();
    final confirmPin = confirmPinController.text.trim();

    if (!RegExp(r'^[0-9]{4}$').hasMatch(newPin)) {
      showMessage('New PIN must contain 4 digits.');
      return;
    }

    if (newPin != confirmPin) {
      showMessage('PINs do not match.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await SecureStorageService.savePin(newPin);

      if (!mounted) return;

      showMessage('Your PIN has been reset successfully.');

      await Future.delayed(
        const Duration(milliseconds: 700),
      );

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      showMessage('Could not reset PIN. Please try again.');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    recoveryController.dispose();
    newPinController.dispose();
    confirmPinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightPink,
      appBar: AppBar(
        title: const Text('Forgot PIN'),
        backgroundColor: lightPink,
        foregroundColor: purple,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 30),

              Icon(
                Icons.lock_reset_rounded,
                size: 65,
                color: purple,
              ),

              const SizedBox(height: 20),

              Text(
                isRecoveryVerified
                    ? 'Create New PIN'
                    : 'Recover Your Vault',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: purple,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                isRecoveryVerified
                    ? 'Enter and confirm your new 4-digit PIN.'
                    : 'Enter your saved recovery key to reset your PIN.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 30),

              if (!isRecoveryVerified) ...[
                TextField(
                  controller: recoveryController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Enter Recovery Key',
                    filled: true,
                    fillColor: lightPurple,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed:
                    isLoading ? null : verifyRecovery,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : const Text('Verify Recovery Key'),
                  ),
                ),
              ] else ...[
                TextField(
                  controller: newPinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 4,
                  decoration: InputDecoration(
                    hintText: 'New 4-digit PIN',
                    counterText: '',
                    filled: true,
                    fillColor: lightPurple,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                TextField(
                  controller: confirmPinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 4,
                  decoration: InputDecoration(
                    hintText: 'Confirm New PIN',
                    counterText: '',
                    filled: true,
                    fillColor: lightPurple,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : resetPin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : const Text('Reset PIN'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}