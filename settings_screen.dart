import 'package:flutter/material.dart';
import '../main.dart';
import 'home_screen.dart';
import 'search_screen.dart';

class SettingsScreen extends StatefulWidget {
const SettingsScreen({super.key});

@override
State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
bool biometric = false;
bool autoLock = true;

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text(
'Settings',
style: TextStyle(fontWeight: FontWeight.bold),
),
),
body: ListView(
padding: const EdgeInsets.all(20),
children: [
const Text(
'Security',
style: TextStyle(
fontSize: 22,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
const ListTile(
leading: Icon(Icons.password, color: purple),
title: Text('Change PIN'),
trailing: Icon(Icons.arrow_forward_ios, size: 16),
),
SwitchListTile(
secondary: const Icon(
Icons.fingerprint,
color: purple,
),
title: const Text('Biometric Lock'),
value: biometric,
activeColor: purple,
onChanged: (value) {
setState(() {
biometric = value;
});
},
),
SwitchListTile(
secondary: const Icon(
Icons.lock_clock,
color: purple,
),
title: const Text('Auto-lock'),
value: autoLock,
activeColor: purple,
onChanged: (value) {
setState(() {
autoLock = value;
});
},
),
const SizedBox(height: 20),
const Text(
'Other',
style: TextStyle(
fontSize: 22,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
const ListTile(
leading: Icon(Icons.backup, color: purple),
title: Text('Backup & Export'),
trailing: Icon(Icons.arrow_forward_ios, size: 16),
),
const ListTile(
leading: Icon(
Icons.privacy_tip_outlined,
color: purple,
),
title: Text('Privacy'),
trailing: Icon(Icons.arrow_forward_ios, size: 16),
),
const ListTile(
leading: Icon(Icons.info_outline, color: purple),
title: Text('About Secure Vault'),
subtitle: Text('Version 1.0.0'),
),
],
),
bottomNavigationBar: BottomNavigationBar(
currentIndex: 2,
selectedItemColor: purple,
onTap: (index) {
if (index == 0) {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => const HomeScreen(),
),
);
} else if (index == 1) {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => const SearchScreen(),
),
);
}
},
items: const [
BottomNavigationBarItem(
icon: Icon(Icons.home_outlined),
label: 'Home',
),
BottomNavigationBarItem(
icon: Icon(Icons.search),
label: 'Search',
),
BottomNavigationBarItem(
icon: Icon(Icons.settings_outlined),
label: 'Settings',
),
],
),
);
}
}
