
import 'package:flutter/material.dart';
import '../main.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
const HomeScreen({super.key});

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Row(
children: [
Container(
height: 38,
width: 38,
decoration: BoxDecoration(
color: purple,
borderRadius: BorderRadius.circular(10),
),
child: const Icon(
Icons.lock,
color: Colors.white,
size: 23,
),
),
const SizedBox(width: 10),
const Text(
'Secure Vault',
style: TextStyle(fontWeight: FontWeight.bold),
),
],
),
actions: [
IconButton(
onPressed: () {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => const SettingsScreen(),
),
);
},
icon: const Icon(Icons.settings_outlined),
),
],
),
body: Padding(
padding: const EdgeInsets.all(20),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text('Hello there!'),
const SizedBox(height: 8),
const Text(
'Your Vault',
style: TextStyle(
fontSize: 28,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 20),
ListTile(
tileColor: lightPurple,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(15),
),
leading: const Icon(Icons.search),
title: const Text('Search your vault'),
trailing: const Icon(Icons.arrow_forward_ios),
onTap: () {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => const SearchScreen(),
),
);
},
),
const SizedBox(height: 25),
const Text(
'Categories',
style: TextStyle(
fontSize: 21,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 12),
const CategoryTile(
title: 'Notes',
icon: Icons.note_alt_outlined,
),
const CategoryTile(
title: 'Wi-Fi Details',
icon: Icons.wifi,
),
const CategoryTile(
title: 'PINs',
icon: Icons.password,
),
const CategoryTile(
title: 'Personal Records',
icon: Icons.person_outline,
),
const CategoryTile(
title: 'Office',
icon: Icons.work_outline,
),
],
),
),
bottomNavigationBar: BottomNavigationBar(
currentIndex: 0,
selectedItemColor: purple,
onTap: (index) {
if (index == 1) {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => const SearchScreen(),
),
);
} else if (index == 2) {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => const SettingsScreen(),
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

class CategoryTile extends StatelessWidget {
final String title;
final IconData icon;

const CategoryTile({
super.key,
required this.title,
required this.icon,
});

@override
Widget build(BuildContext context) {
return Card(
color: Colors.white,
child: ListTile(
leading: Icon(icon, color: purple),
title: Text(title),
trailing: const Icon(
Icons.arrow_forward_ios,
size: 16,
),
),
);
}
}