import 'package:flutter/material.dart';
import '../main.dart';
import 'biometric_screen.dart';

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
final TextEditingController confirmController =
TextEditingController();

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Confirm PIN')),
body: Padding(
padding: const EdgeInsets.all(25),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Text(
'Step 2 of 3',
style: TextStyle(color: purple),
),
const SizedBox(height: 20),
const Text(
'Enter your PIN again',
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 25),
TextField(
controller: confirmController,
keyboardType: TextInputType.number,
obscureText: true,
maxLength: 4,
textAlign: TextAlign.center,
decoration: const InputDecoration(
hintText: 'Confirm PIN',
border: OutlineInputBorder(),
),
),
const SizedBox(height: 20),
SizedBox(
width: double.infinity,
child: ElevatedButton(
onPressed: () {
if (confirmController.text == widget.pin) {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) =>
const BiometricScreen(),
),
);
} else {
ScaffoldMessenger.of(context)
    .showSnackBar(
const SnackBar(
content: Text('PIN does not match'),
),
);
}
},
child: const Text('Confirm PIN'),
),
),
],
),
),
);
}

@override
void dispose() {
confirmController.dispose();
super.dispose();
}
}