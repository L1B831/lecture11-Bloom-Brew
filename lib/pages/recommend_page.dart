import 'package:flutter/material.dart';

/// 第5课：ListView.builder 滚动列表
/// 用 ListView.builder 显示奶茶列表（itemBuilder 按需创建，不一次性建全部）
class RecommendPage extends StatelessWidget {
  const RecommendPage({super.key});

  // 第5课先用静态数据，第8课再换成模型
  final List<Map<String, String>> teas = const [
    {'name': '生椰拿铁', 'brand': '瑞幸', 'kcal': '179'},
    {'name': '橙C美式', 'brand': '瑞幸', 'kcal': '120'},
    {'name': '焦糖玛奇朵', 'brand': '星巴克', 'kcal': '250'},
    {'name': '抹茶拿铁', 'brand': '星巴克', 'kcal': '200'},
    {'name': '多肉葡萄', 'brand': '喜茶', 'kcal': '280'},
    {'name': '芝芝莓莓', 'brand': '喜茶', 'kcal': '220'},
    {'name': '豆乳玉麒麟', 'brand': '茶百道', 'kcal': '310'},
    {'name': '杨枝甘露', 'brand': '茶百道', 'kcal': '260'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推荐奶茶')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: teas.length,
        itemBuilder: (context, index) {
          final tea = teas[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.local_cafe, color: Color(0xFFA9714B)),
              title: Text('${tea['brand']} · ${tea['name']}'),
              subtitle: Text('${tea['kcal']} kcal'),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
    );
  }
}
