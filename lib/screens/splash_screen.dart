import 'package:flutter/material.dart';
import '../main.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatelessWidget {
const SplashScreen({super.key});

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
ElevatedButton(
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) =>
const OnboardingScreen(),
),
);
},
child: const Text('Get Started'),
),
],
),
),
);
}
}