import 'package:flutter/material.dart';

import '../main.dart';
import '../services/secure_storage_service.dart';
import 'recovery_key_screen.dart';

class ConfirmPinScreen extends StatefulWidget {
  final String pin;

  const ConfirmPinScreen({
    super.key,
    required this.pin,
  });

  @override
  State<ConfirmPinScreen> createState() =>
      _ConfirmPinScreenState();
}

class _ConfirmPinScreenState
    extends State<ConfirmPinScreen> {
  final TextEditingController pinController =
  TextEditingController();

  bool isLoading = false;

  Future<void> confirmPin() async {
    final confirmPin = pinController.text.trim();

    if (confirmPin.length != 4 ||
        !RegExp(r'^[0-9]{4}$').hasMatch(confirmPin)) {
      showMessage('Enter a valid 4-digit PIN.');
      return;
    }

    if (confirmPin != widget.pin) {
      showMessage('PIN does not match. Try again.');
      pinController.clear();
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await SecureStorageService.savePin(widget.pin);

      final recoveryKey =
      await SecureStorageService.saveRecoveryKey();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => RecoveryKeyScreen(
            recoveryKey: recoveryKey,
          ),
        ),
      );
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

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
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
      appBar: AppBar(
        title: const Text('Confirm PIN'),
        backgroundColor: lightPink,
        foregroundColor: purple,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 65,
              color: purple,
            ),

            const SizedBox(height: 25),

            Text(
              'Confirm Your PIN',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: purple,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Enter your 4-digit PIN again.',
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
                hintText: 'Enter PIN',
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
                onPressed: isLoading ? null : confirmPin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: purple,
                  foregroundColor: Colors.white,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text('Confirm PIN'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}