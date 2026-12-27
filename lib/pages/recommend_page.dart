import 'package:flutter/material.dart';

/// 第4课：推荐奶茶页（占位，第5课会加 ListView）
class RecommendPage extends StatelessWidget {
  const RecommendPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推荐奶茶')),
      body: const Center(child: Text('这里会显示奶茶列表')),
    );
  }
}
