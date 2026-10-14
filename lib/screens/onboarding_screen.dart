import 'package:flutter/material.dart';
import '../main.dart';
import 'create_pin_screen.dart';

class OnboardingScreen extends StatelessWidget {
const OnboardingScreen({super.key});

@override
Widget build(BuildContext context) {
return Scaffold(
body: Padding(
padding: const EdgeInsets.all(25),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Icon(
Icons.verified_user,
size: 90,
color: purple,
),
const SizedBox(height: 25),
const Text(
'Your private information, protected.',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 26,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 15),
const Text(
'Keep your notes, Wi-Fi details and personal '
'information together in one place.',
textAlign: TextAlign.center,
),
const SizedBox(height: 30),
Container(
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: lightPurple,
borderRadius: BorderRadius.circular(15),
),
child: const Text(
'Your personal vault, in one simple app.',
textAlign: TextAlign.center,
),
),
const SizedBox(height: 30),
SizedBox(
width: double.infinity,
child: ElevatedButton(
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) =>
const CreatePinScreen(),
),
);
},
child: const Text('Create My PIN'),
),
),
],
),
),
);
}
}