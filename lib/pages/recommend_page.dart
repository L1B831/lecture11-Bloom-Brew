import 'package:flutter/material.dart';

/// 第7课：FutureBuilder 模拟异步请求
/// 用 Future.delayed 模拟网络延迟，FutureBuilder 三态渲染（加载中/成功/失败）
class RecommendPage extends StatefulWidget {
  const RecommendPage({super.key});

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage> {
  // 模拟从服务器拉取奶茶列表（实际是本地数据 + 延迟）
  Future<List<Map<String, String>>> _fetchTeas() async {
    await Future.delayed(const Duration(milliseconds: 800)); // 模拟网络延迟
    return const [
      {'name': '生椰拿铁', 'brand': '瑞幸', 'kcal': '179'},
      {'name': '橙C美式', 'brand': '瑞幸', 'kcal': '120'},
      {'name': '焦糖玛奇朵', 'brand': '星巴克', 'kcal': '250'},
      {'name': '抹茶拿铁', 'brand': '星巴克', 'kcal': '200'},
      {'name': '多肉葡萄', 'brand': '喜茶', 'kcal': '280'},
      {'name': '芝芝莓莓', 'brand': '喜茶', 'kcal': '220'},
      {'name': '豆乳玉麒麟', 'brand': '茶百道', 'kcal': '310'},
      {'name': '杨枝甘露', 'brand': '茶百道', 'kcal': '260'},
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推荐奶茶')),
      // 第7课：FutureBuilder 三态渲染
      body: FutureBuilder<List<Map<String, String>>>(
        future: _fetchTeas(),
        builder: (context, snapshot) {
          // 状态1：加载中
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // 状态2：出错
          if (snapshot.hasError) {
            return Center(child: Text('加载失败：${snapshot.error}'));
          }
          // 状态3：成功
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
                  title: Text('${tea['brand']} · ${tea['name']}'),
                  subtitle: Text('${tea['kcal']} kcal'),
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
