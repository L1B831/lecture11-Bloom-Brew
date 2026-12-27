import 'package:flutter/material.dart';
import 'pages/home_page.dart';

/// 第1课：应用入口与 MaterialApp 骨架
void main() {
  runApp(const BloomBrewApp());
}

class BloomBrewApp extends StatelessWidget {
  const BloomBrewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bloom & Brew',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        scaffoldBackgroundColor: const Color(0xFFF7F1E8),
      ),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
