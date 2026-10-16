import 'package:flutter/material.dart';
import '../main.dart';
import 'home_screen.dart';

class BiometricScreen extends StatelessWidget {
const BiometricScreen({super.key});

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
'Fingerprint access can make unlocking '
'your vault more convenient.',
textAlign: TextAlign.center,
),
const SizedBox(height: 30),
SizedBox(
width: double.infinity,
child: ElevatedButton(
onPressed: () {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) =>
const HomeScreen(),
),
);
},
child: const Text('Continue to Vault'),
),
),
TextButton(
onPressed: () {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) =>
const HomeScreen(),
),
);
},
child: const Text('Skip for now'),
),
],
),
),
);
}
}