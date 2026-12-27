import 'package:flutter/material.dart';
import '../models/tea.dart';

/// 第8课：用强类型 Tea 模型替代 Map<String, String>
class RecommendPage extends StatefulWidget {
  const RecommendPage({super.key});

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage> {
  Future<List<Tea>> _fetchTeas() async {
    await Future.delayed(const Duration(milliseconds: 800));
    // 第8课：把 JSON 列表转成 Tea 对象列表
    return teaJsonList.map((json) => Tea.fromJson(json)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推荐奶茶')),
      body: FutureBuilder<List<Tea>>(
        future: _fetchTeas(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('加载失败：${snapshot.error}'));
          }
          final teas = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: teas.length,
            itemBuilder: (context, index) {
              final tea = teas[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.local_cafe, color: Color(0xFFA9714B)),
                  title: Text('${tea.brand} · ${tea.name}'),
                  subtitle: Text('${tea.kcal} kcal · 适合${tea.mood}'),
                  trailing: const Icon(Icons.chevron_right),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
