import 'package:flutter/material.dart';
import 'pages/scene_page.dart';
import 'services/local_store.dart';

/// 第1课：应用入口与 MaterialApp 骨架
/// 第10课：initState 初始化本地存储
/// 第11课：启动页是 Three.js 3D 场景
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStore.instance.init();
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
      home: const ScenePage(), // 第11课：先看 3D 场景，推门进去才到主页
      debugShowCheckedModeBanner: false,
    );
  }
}
