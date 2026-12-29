import 'package:flutter/material.dart';
import '../main.dart';
import '../services/secure_storage_service.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({super.key});

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  final TextEditingController currentPinController =
  TextEditingController();

  final TextEditingController newPinController =
  TextEditingController();

  final TextEditingController confirmPinController =
  TextEditingController();

  bool isLoading = false;

  Future<void> changePin() async {
    final currentPin = currentPinController.text.trim();
    final newPin = newPinController.text.trim();
    final confirmPin = confirmPinController.text.trim();

    if (currentPin.length != 4 ||
        !RegExp(r'^[0-9]{4}$').hasMatch(currentPin)) {
      showMessage('Enter your current 4-digit PIN');
      return;
    }

    if (newPin.length != 4 ||
        !RegExp(r'^[0-9]{4}$').hasMatch(newPin)) {
      showMessage('Enter a valid new 4-digit PIN');
      return;
    }

    if (newPin == currentPin) {
      showMessage('New PIN must be different from current PIN');
      return;
    }

    if (newPin != confirmPin) {
      showMessage('New PINs do not match');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final isCorrect =
      await SecureStorageService.verifyPin(currentPin);

      if (!mounted) return;

      if (!isCorrect) {
        showMessage('Current PIN is incorrect');
        return;
      }

      await SecureStorageService.savePin(newPin);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN changed successfully!'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      showMessage('Could not change PIN. Please try again.');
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

  Widget pinField({
    required String label,
    required TextEditingController controller,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      maxLength: 4,
      textAlign: TextAlign.center,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'Enter 4-digit PIN',
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Change PIN'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Center(
              child: Icon(
                Icons.lock_reset,
                size: 85,
                color: purple,
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'Update Your PIN',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 30),

            pinField(
              label: 'Current PIN',
              controller: currentPinController,
            ),

            const SizedBox(height: 15),

            pinField(
              label: 'New PIN',
              controller: newPinController,
            ),

            const SizedBox(height: 15),

            pinField(
              label: 'Confirm New PIN',
              controller: confirmPinController,
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : changePin,
                child: isLoading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text('Update PIN'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    currentPinController.dispose();
    newPinController.dispose();
    confirmPinController.dispose();
    super.dispose();
  }
}