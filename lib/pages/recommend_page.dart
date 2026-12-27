import 'package:flutter/material.dart';
import '../models/tea.dart';
import 'tea_detail_page.dart';

/// 第9课：Hero 转场 - 列表页卡片用 Hero 包裹，点击跳详情页
class RecommendPage extends StatefulWidget {
  const RecommendPage({super.key});

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage> {
  Future<List<Tea>> _fetchTeas() async {
    await Future.delayed(const Duration(milliseconds: 800));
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
                  // 第9课：Hero 包裹 leading 图标，与详情页同 tag
                  leading: Hero(
                    tag: 'tea-${tea.name}',
                    child: const Icon(Icons.local_cafe, color: Color(0xFFA9714B)),
                  ),
                  title: Text('${tea.brand} · ${tea.name}'),
                  subtitle: Text('${tea.kcal} kcal · 适合${tea.mood}'),
                  trailing: const Icon(Icons.chevron_right),
                  // 第9课：点击跳转详情页，Hero 自动飞越
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TeaDetailPage(tea: tea)),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
