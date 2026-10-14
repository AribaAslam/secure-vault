
import 'package:flutter/material.dart';
import '../main.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

class SearchScreen extends StatefulWidget {
const SearchScreen({super.key});

@override
State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
String searchText = '';

final List<String> items = [
'Wi-Fi Details',
'Personal Notes',
'Recovery Information',
'Important Records',
];

@override
Widget build(BuildContext context) {
final results = items.where((item) {
return item.toLowerCase().contains(
searchText.toLowerCase(),
);
}).toList();

return Scaffold(
appBar: AppBar(
title: const Text(
'Search Vault',
style: TextStyle(fontWeight: FontWeight.bold),
),
),
body: Padding(
padding: const EdgeInsets.all(20),
child: Column(
children: [
TextField(
onChanged: (value) {
setState(() {
searchText = value;
});
},
decoration: InputDecoration(
hintText: 'Search items...',
prefixIcon: const Icon(Icons.search),
filled: true,
fillColor: lightPurple,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(15),
borderSide: BorderSide.none,
),
),
),
const SizedBox(height: 20),
Expanded(
child: results.isEmpty
? const Center(
child: Text('No items found'),
)
    : ListView.builder(
itemCount: results.length,
itemBuilder: (context, index) {
return Card(
color: Colors.white,
child: ListTile(
leading: const Icon(
Icons.description_outlined,
color: purple,
),
title: Text(results[index]),
),
);
},
),
),
],
),
),
bottomNavigationBar: BottomNavigationBar(
currentIndex: 1,
selectedItemColor: purple,
onTap: (index) {
if (index == 0) {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => const HomeScreen(),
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