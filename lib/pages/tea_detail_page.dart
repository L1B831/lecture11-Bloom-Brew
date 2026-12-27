import 'package:flutter/material.dart';
import '../models/tea.dart';

/// 第9课：Hero 转场与动画
/// 点击奶茶卡片时，Hero 标签共享元素转场到详情页
class TeaDetailPage extends StatelessWidget {
  final Tea tea;
  const TeaDetailPage({super.key, required this.tea});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tea.name)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 第9课：Hero 共享元素转场（与列表页同 tag）
            Hero(
              tag: 'tea-${tea.name}',
              child: const Icon(Icons.local_cafe, size: 120, color: Color(0xFFA9714B)),
            ),
            const SizedBox(height: 24),
            Text('${tea.brand} · ${tea.name}', style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 8),
            Text('${tea.kcal} kcal · 适合${tea.mood}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('返回'),
            ),
          ],
        ),
      ),
    );
  }
}
