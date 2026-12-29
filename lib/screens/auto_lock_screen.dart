import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';

class AutoLockScreen extends StatefulWidget {
  const AutoLockScreen({super.key});

  @override
  State<AutoLockScreen> createState() => _AutoLockScreenState();
}

class _AutoLockScreenState extends State<AutoLockScreen> {
  String selectedTime = '1 minute';
  bool isLoading = true;

  final List<String> times = [
    'Immediately',
    '1 minute',
    '5 minutes',
    '15 minutes',
    'Never',
  ];

  @override
  void initState() {
    super.initState();
    loadAutoLock();
  }

  Future<void> loadAutoLock() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTime = prefs.getString('auto_lock_time');

    if (!mounted) return;

    setState(() {
      if (savedTime != null && times.contains(savedTime)) {
        selectedTime = savedTime;
      }
      isLoading = false;
    });
  }

  Future<void> saveAutoLock(String time) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('auto_lock_time', time);

    if (!mounted) return;

    setState(() {
      selectedTime = time;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Auto-lock preference saved'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Auto-lock',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: purple),
      )
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 35),
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: lightPurple,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.access_time,
                size: 55,
                color: purple,
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Lock when inactive',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose how quickly Secure Vault locks '
                  'after you leave the app.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: lightPurple),
                ),
                child: ListView.separated(
                  itemCount: times.length,
                  separatorBuilder: (context, index) {
                    return const Divider(height: 1);
                  },
                  itemBuilder: (context, index) {
                    final time = times[index];

                    return RadioListTile<String>(
                      value: time,
                      groupValue: selectedTime,
                      activeColor: purple,
                      title: Text(time),
                      subtitle: time == 'Immediately'
                          ? const Text(
                        'Most secure',
                        style: TextStyle(
                          color: Color(0xFF66917D),
                        ),
                      )
                          : time == 'Never'
                          ? const Text(
                        'Not recommended',
                        style: TextStyle(
                          color: Colors.redAccent,
                        ),
                      )
                          : null,
                      onChanged: (value) {
                        if (value != null) {
                          saveAutoLock(value);
                        }
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightPurple,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.shield_outlined),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Shorter lock times keep your private '
                          'information safer.',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}