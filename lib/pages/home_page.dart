import 'package:flutter/material.dart';

/// 第3课：有状态页面与 setState
/// 把日记本卡片改造成 StatefulWidget，点击按钮后显示聊天界面
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _showChat = false; // 控制日记本卡片 vs 聊天界面切换

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F1E8),
      body: SafeArea(
        child: _showChat ? _buildChat() : _buildDiary(),
      ),
    );
  }

  Widget _buildDiary() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bloom & Brew',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3D2E22),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'a cup for every mood',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF7A6355),
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 40),
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '日记本',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 12),
                  Text(
                    '初次见面，你好鸭？\n那么现在，告诉我你的心情吧',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: Color(0xFF5A4A3A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                setState(() => _showChat = true); // 切换到聊天界面
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFA9714B),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text(
                '好的，这就开始',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChat() {
    return const Center(
      child: Text(
        '小张店员：\n没关系的，我陪你',
        style: TextStyle(fontSize: 18, height: 1.8),
      ),
    );
  }
}
