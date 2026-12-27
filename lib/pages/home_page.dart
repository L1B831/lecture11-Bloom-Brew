import 'package:flutter/material.dart';
import 'recommend_page.dart';

/// 第4课：页面导航与路由跳转
/// 聊天界面加一个"推荐奶茶"按钮，点击跳转到推荐奶茶页
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _showChat = false;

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
              onPressed: () => setState(() => _showChat = true),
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
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '小张店员：\n没关系的，我陪你',
            style: TextStyle(fontSize: 18, height: 1.8),
          ),
          const SizedBox(height: 32),
          // 第6课：TextField 聊天输入框
          TextField(
            decoration: InputDecoration(
              hintText: '和小张说说今天吧…',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            onSubmitted: (text) {
              // 第6课：提交后简单回复
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('小张：好的，我给你推荐一杯')),
              );
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RecommendPage()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA9714B),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
            child: const Text('看看推荐奶茶', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
