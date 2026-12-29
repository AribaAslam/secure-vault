import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../main.dart';
import 'biometric_screen.dart';

class RecoveryKeyScreen extends StatefulWidget {
  final String recoveryKey;

  const RecoveryKeyScreen({
    super.key,
    required this.recoveryKey,
  });

  @override
  State<RecoveryKeyScreen> createState() =>
      _RecoveryKeyScreenState();
}

class _RecoveryKeyScreenState
    extends State<RecoveryKeyScreen> {
  bool isSaved = false;

  void copyRecoveryKey() {
    Clipboard.setData(
      ClipboardData(text: widget.recoveryKey),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recovery key copied!'),
      ),
    );
  }

  void continueToBiometric() {
    if (!isSaved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please save your recovery key first.',
          ),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const BiometricScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightPink,
      appBar: AppBar(
        title: const Text('Recovery Key'),
        backgroundColor: lightPink,
        foregroundColor: purple,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),

              Icon(
                Icons.key_rounded,
                size: 65,
                color: purple,
              ),

              const SizedBox(height: 20),

              Text(
                'Your Recovery Key',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: purple,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Save this key somewhere safe. '
                    'You can use it if you forget your PIN.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 30),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: purple.withValues(alpha: 0.3),
                  ),
                ),
                child: SelectableText(
                  widget.recoveryKey,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: purple,
                    letterSpacing: 1,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              OutlinedButton.icon(
                onPressed: copyRecoveryKey,
                icon: const Icon(Icons.copy),
                label: const Text('Copy Recovery Key'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: purple,
                ),
              ),

              const SizedBox(height: 25),

              CheckboxListTile(
                value: isSaved,
                onChanged: (value) {
                  setState(() {
                    isSaved = value ?? false;
                  });
                },
                activeColor: purple,
                controlAffinity:
                ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'I have saved my recovery key safely.',
                  style: TextStyle(fontSize: 14),
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isSaved
                      ? continueToBiometric
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}