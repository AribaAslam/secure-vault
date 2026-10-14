import 'package:flutter/material.dart';
import '../main.dart';
import 'confirm_pin_screen.dart';

class CreatePinScreen extends StatefulWidget {
const CreatePinScreen({super.key});

@override
State<CreatePinScreen> createState() =>
_CreatePinScreenState();
}

class _CreatePinScreenState extends State<CreatePinScreen> {
final TextEditingController pinController =
TextEditingController();

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Create PIN')),
body: Padding(
padding: const EdgeInsets.all(25),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Text(
'Step 1 of 3',
style: TextStyle(color: purple),
),
const SizedBox(height: 20),
const Text(
'Create your 4-digit PIN',
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 25),
TextField(
controller: pinController,
keyboardType: TextInputType.number,
obscureText: true,
maxLength: 4,
textAlign: TextAlign.center,
decoration: const InputDecoration(
hintText: 'Enter PIN',
border: OutlineInputBorder(),
),
),
const SizedBox(height: 20),
SizedBox(
width: double.infinity,
child: ElevatedButton(
onPressed: () {
if (pinController.text.length == 4) {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) =>
ConfirmPinScreen(
pin: pinController.text,
),
),
);
} else {
ScaffoldMessenger.of(context)
    .showSnackBar(
const SnackBar(
content: Text(
'Enter a 4-digit PIN',
),
),
);
}
},
child: const Text('Continue'),
),
),
],
),
),
);
}

@override
void dispose() {
pinController.dispose();
super.dispose();
}
}