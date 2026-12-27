import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import 'favorites_page.dart';
import 'recommend_page.dart';
import 'record_page.dart';
import 'settings_page.dart';

/// 主框架：底部导航 4 项，用 IndexedStack 保留各页状态。
/// 知识点：第 6 章布局、第 8 章状态管理、第 7 章页面结构。
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialIndex = 0});
  final int initialIndex;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index = widget.initialIndex;

  /// 每次切换 tab 时重建页面，确保收藏页/记录页能刷新最新数据。
  List<Widget> get _pages => const [
        RecommendPage(),
        FavoritesPage(),
        RecordPage(),
        SettingsPage(),
      ];

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final titles = [
      s.t('推荐奶茶', 'Recommended', 'လက်ဖက်ရည် အကြံပြုချက်'),
      s.t('我的收藏', 'Favorites', 'သိမ်းဆည်းထားသည်'),
      s.t('摄入记录', 'Drink Log', 'သောက်သုံးမှု မှတ်တမ်း'),
      s.t('我的', 'Me', 'ကျွန်ုပ်'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index])),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.local_cafe_outlined),
            selectedIcon: const Icon(Icons.local_cafe),
            label: s.t('推荐', 'Teas', 'အကြံပြု'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline),
            selectedIcon: const Icon(Icons.favorite),
            label: s.t('收藏', 'Saved', 'သိမ်းဆည်း'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: s.t('记录', 'Log', 'မှတ်တမ်း'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: s.t('我的', 'Me', 'ကျွန်ုပ်'),
          ),
        ],
      ),
    );
  }
}
