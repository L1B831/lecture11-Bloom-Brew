import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../l10n/app_strings.dart';
import '../data/local_store.dart';
import 'chat_page.dart';

/// 3D 蓝花楹小店：用 WebView 承载 Three.js 场景。
/// 知识点：第 5 章资源加载、第 9 章页面转场动画。
class ScenePage extends StatefulWidget {
  const ScenePage({super.key});

  @override
  State<ScenePage> createState() => _ScenePageState();
}

class _ScenePageState extends State<ScenePage> {
  late final WebViewController _controller;
  bool _pageReady = false;
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF2A2B4E))
      ..addJavaScriptChannel(
        'SceneBridge',
        onMessageReceived: (message) {
          if (message.message == 'enter_shop') _enterShop();
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() => _pageReady = true);
            _applyLocale();
          },
        ),
      )
      ..loadFlutterAsset('assets/three/index.html');
  }

  /// 把 3D 页面里的按钮文字换成当前语言（WebView 与 Flutter 的文案对齐）。
  void _applyLocale() {
    if (!mounted) return;
    final s = context.s;
    final data = {
      'day': s.t('白天', 'Day', 'နေ့'),
      'dusk': s.t('黄昏', 'Dusk', 'ညနေ'),
      'night': s.t('夜晚', 'Night', 'ည'),
      'reset': s.t('复位', 'Reset', 'ပြန်လည်'),
      'door': s.t('看店门', 'Door', 'တံခါး'),
      'petal': s.t('落花', 'Petals', 'ပန်းပွင့်'),
      'enter': s.t('推门进去 →', 'Step inside →', 'တံခါးဖွင့်ဝင်ရန် →'),
      'slogan': s.t(
        'a cup for every mood',
        'a cup for every mood',
        'ခံစားချက်တိုင်းအတွက် တစ်ခွက်',
      ),
      'hint': s.t(
        '拖拽旋转 · 滚轮缩放 · 点击树冠落花',
        'Drag to orbit · Scroll to zoom · Tap the canopy for petals',
        'ဆွဲပြီး လှည့်ပါ · ဖိဆွဲပြီး ချဲ့ပါ · ပန်းပွင့်အတွက် သစ်ပင်ထိပ်ကို နှိပ်ပါ',
      ),
      'loading': s.t('正在布置小店…', 'Setting up the shop…', 'ဆိုင်ကို ပြင်ဆင်နေသည်…'),
    };
    _controller.runJavaScript('''
(() => {
  const L = ${jsonEncode(data)};
  document.querySelectorAll('[data-time]').forEach((b) => {
    const k = b.dataset.time;
    if (L[k]) b.textContent = L[k];
  });
  const set = (id, k) => {
    const el = document.getElementById(id);
    if (el && L[k]) el.textContent = L[k];
  };
  set('btnReset', 'reset');
  set('btnDoor', 'door');
  set('btnPetal', 'petal');
  set('btnEnter', 'enter');
  set('loading', 'loading');
  const small = document.querySelector('.brand small');
  if (small && L.slogan) small.textContent = L.slogan;
  const hint = document.querySelector('.hint');
  if (hint && L.hint) hint.textContent = L.hint;
})();
''');
  }

  void _enterShop() async {
    if (_entered) return;
    _entered = true;
    // 清空之前的聊天缓存，确保日记本卡片正确显示
    await LocalStore.instance.saveChat([]);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, _, _) => const ChatPage(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 全屏沉浸式：WebView 直接占满整个屏幕，3D 场景用 cover 方式填满。
    // 不再做 4:3 letterbox，不再留奶白边距。
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: WebViewWidget(controller: _controller),
          ),
          if (!_pageReady)
            ColoredBox(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Color(0xFFF0D8B8),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.s.t(
                        '正在布置小店…',
                        'Setting up the shop…',
                        'ဆိုင်ကို ပြင်ဆင်နေသည်…',
                      ),
                      style: const TextStyle(
                        color: Color(0xFFD8CCE8),
                        fontSize: 13,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
