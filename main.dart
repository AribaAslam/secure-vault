import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
runApp(const SecureVaultApp());
}

const purple = Color(0xFF795581);
const lightPink = Color(0xFFFFF9FC);
const lightPurple = Color(0xFFF2EAF4);

class SecureVaultApp extends StatelessWidget {
const SecureVaultApp({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,
title: 'Secure Vault',
theme: ThemeData(
scaffoldBackgroundColor: lightPink,
colorScheme: ColorScheme.fromSeed(
seedColor: purple,
),
useMaterial3: true,
appBarTheme: const AppBarTheme(
backgroundColor: lightPink,
foregroundColor: Colors.black,
elevation: 0,
),
elevatedButtonTheme: ElevatedButtonThemeData(
style: ElevatedButton.styleFrom(
backgroundColor: purple,
foregroundColor: Colors.white,
padding: const EdgeInsets.all(15),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(16),
),
),
),
),
home: const SplashScreen(),
);
}
}