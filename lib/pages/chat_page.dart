import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/api.dart';
import '../data/local_store.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../data/tea_text.dart';
import '../l10n/app_strings.dart';
import 'home_shell.dart';
import 'postcard_page.dart';
import 'tea_detail_page.dart';
import 'wooden_box_page.dart';

/// 心情日记：和小张聊天，识别心情后推送奶茶卡片。
/// 知识点：第 11 章请求与错误三分类、第 4 章 JSON、第 10 章本地缓存先旧后新。
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _typing = false;
  bool _booting = true;
  final List<String> _recommendedTeaIds = []; // 记录已推荐过的奶茶id，避免重复

  @override
  void initState() {
    super.initState();
    _loadCacheFirst();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// 先旧后新：先读本地缓存立刻渲染，再异步拉上下文。
  Future<void> _loadCacheFirst() async {
    final cached = await LocalStore.instance.loadChat();
    if (!mounted) return;
    if (cached.isNotEmpty) {
      setState(() {
        _messages
          ..clear()
          ..addAll(cached);
        _booting = false;
      });
      _scrollToEnd();
    } else {
      // 第一次进入：显示日记本卡片，不自动添加消息
      setState(() => _booting = false);
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _persist() => LocalStore.instance.saveChat(_messages);

  void _add(ChatMessage m) {
    setState(() => _messages.add(m));
    _scrollToEnd();
    _persist();
  }

  Future<void> _sendMood(String mood, String label, String emoji) async {
    _add(
      ChatMessage(
        id: 'u${DateTime.now().microsecondsSinceEpoch}',
        sender: 'user',
        type: 'text',
        text: '$emoji $label',
        ts: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _ask(mood, label);
  }

  Future<void> _sendText() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    _add(
      ChatMessage(
        id: 'u${DateTime.now().microsecondsSinceEpoch}',
        sender: 'user',
        type: 'text',
        text: text,
        ts: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    await _ask(_guessMood(text), '');
  }

  String _guessMood(String text) {
    // 换一杯：用户想换别的奶茶，直接重新推荐
    if (text.contains('换一杯') || text.contains('换一个') || text.contains('别的')) {
      return 'swap';
    }
    const keywords = {
      'sad': ['难过', '哭', '失落', '委屈', '不开心'],
      'tired': ['累', '困', '疲惫', '撑不住'],
      'anxious': ['焦虑', '紧张', '慌', '压力'],
      'happy': ['开心', '好棒', '顺利', '喜欢'],
      'excited': ['兴奋', '激动', '期待'],
      'calm': ['平静', '安静', '还好'],
    };
    for (final e in keywords.entries) {
      if (e.value.any(text.contains)) return e.key;
    }
    return 'calm';
  }

  Future<void> _ask(String mood, String label) async {
    setState(() => _typing = true);
    try {
      // 换一杯：用所有奶茶池，过滤已推荐的
      final allTeas = await MockApi.fetchAll();
      final available = allTeas.where((t) => !_recommendedTeaIds.contains(t.id)).toList();
      final pool = available.isNotEmpty ? available : allTeas;
      final tea = pool.first;
      if (!mounted) return;
      final s = AppStrings.of(context);
      setState(() {
        _typing = false;
        _recommendedTeaIds.add(tea.id);
        if (mood == 'swap') {
          // 换一杯：简短说明，不重复安慰
          _messages.add(
            ChatMessage(
              id: 'b${DateTime.now().microsecondsSinceEpoch}',
              sender: 'bunny',
              type: 'text',
              text: s.t('好呀，那这杯试试？', 'Sure, how about this one?', 'ဟုတ်ကဲ့၊ ဒီတစ်ခွက် စမ်းကြည့်ပါ။'),
              ts: DateTime.now().millisecondsSinceEpoch,
            ),
          );
        } else {
          // 正常推荐：先安慰几句
          _messages.add(
            ChatMessage(
              id: 'b${DateTime.now().microsecondsSinceEpoch}',
              sender: 'bunny',
              type: 'text',
              text: label.isEmpty
                  ? s.t(
                      '我听见了。先别急着解决，喝点热的吧。',
                      "I hear you. No rush to fix anything — have something warm first.",
                      'ကြားပါတယ်။ အလောတကြီး မဖြေရှင်းပါနဲ့၊ ပူပူလေး သောက်လိုက်ပါ။',
                    )
                  : s.t(
                      '听起来今天$label。没关系的，我陪你。给你挑了这杯，也许刚好。',
                      'Sounds like a $label day. It\'s okay — I\'m with you. I picked this one for you — maybe it fits.',
                      'ယနေ့ $label ဖြစ်ပုံရတယ်။ စိတ်မပူပါနဲ့၊ ငါ နဲ့အတူ ရှိပါတယ်။ ဒီတစ်ခွက် ရွေးပေးလိုက်တယ်။',
                    ),
              ts: DateTime.now().millisecondsSinceEpoch,
            ),
          );
        }
        // 再弹一杯奶茶小卡片
        _messages.add(
          ChatMessage(
            id: 'c${DateTime.now().microsecondsSinceEpoch}',
            sender: 'bunny',
            type: 'card',
            text: tea.name,
            teaId: tea.id,
            ts: DateTime.now().millisecondsSinceEpoch,
          ),
        );
        // 卡片下面加「更多推荐奶茶」
        _messages.add(
          ChatMessage(
            id: 'm${DateTime.now().microsecondsSinceEpoch}',
            sender: 'bunny',
            type: 'more',
            text: s.t('更多推荐奶茶', 'More recommendations', 'ထပ်မံ အကြံပြု'),
            ts: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      });
      _scrollToEnd();
      _persist();
    } on NetError catch (e) {
      if (!mounted) return;
      final s = AppStrings.of(context);
      setState(() {
        _typing = false;
        _messages.add(
          ChatMessage(
            id: 'e${DateTime.now().microsecondsSinceEpoch}',
            sender: 'bunny',
            type: 'error',
            text: s.netError(e.type),
            ts: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      });
      _scrollToEnd();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final moods = [
      ('😔', s.t('有点难过', 'A bit down', 'နည်းနည်း ဝမ်းနည်း'), 'sad'),
      ('😊', s.t('还不错', 'Pretty good', 'မဆိုးပါဘူး'), 'happy'),
      ('😮‍💨', s.t('好累', 'So tired', 'အရမ်းပင်ပန်း'), 'tired'),
      ('🌿', s.t('很平静', 'Calm', 'အေးဆေး'), 'calm'),
      ('😰', s.t('有点焦虑', 'A bit anxious', 'နည်းနည်း စိုးရိမ်'), 'anxious'),
      ('🤩', s.t('超开心', 'So happy', 'အရမ်းပျော်'), 'excited'),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('心情日记', 'Mood Diary', 'စိတ်ခံစားချက် ဒိုင်ယာရီ')),
        actions: [
          // 小木盒按钮（原来的信封位置）
          IconButton(
            tooltip: s.t('小木盒', 'Wooden box', 'သစ်သားသေတ္တာ'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WoodenBoxPage()),
              );
            },
            icon: const Icon(Icons.inventory_2_outlined),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeShell()),
              );
            },
            child: Text(s.t('去逛逛', 'Browse', 'လည်ပတ်ရန်')),
          ),
        ],
      ),
      body: _messages.isEmpty && !_booting
          ? _DiaryCard(onStart: () {
              setState(() {
                _messages.add(
                  ChatMessage(
                    id: 'hello',
                    sender: 'bunny',
                    type: 'text',
                    text: '你好呀～今天过得怎么样？和我说说吧。',
                    ts: DateTime.now().millisecondsSinceEpoch,
                  ),
                );
              });
            })
          : Column(
              children: [
                Expanded(
                  child: _booting
                      ? const Center(
                          child: CircularProgressIndicator(color: kCaramel),
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          itemCount: _messages.length + (_typing ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == _messages.length) {
                              return const _TypingBubble();
                            }
                            return _MessageBubble(message: _messages[index]);
                          },
                        ),
                ),
                _MoodBar(moods: moods, onPick: _sendMood),
                _InputBar(controller: _input, onSend: _sendText),
              ],
            ),
    );
  }
}

/// 日记本卡片：推门进去后第一次看到的欢迎页（按设计稿 (2)）
class _DiaryCard extends StatelessWidget {
  const _DiaryCard({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final now = DateTime.now();
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE8DCC8), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 顶部：日记本标题栏
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: const Color(0xFFE8DCC8), width: 1),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.menu_book_rounded,
                      size: 20, color: kCaramel),
                  const SizedBox(width: 8),
                  Text(
                    s.t('日记本', 'Diary', 'ဒိုင်ယာရီ'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF5D4037),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // 日期
            Text(
              '${now.year}年${now.month}月',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF8D6E63),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            // 欢迎语
            Text(
              s.t('初次见面，你好鸭？', 'Nice to meet you?', 'ပထမဆုံး တွေ့တာ မင်္ဂလာပါလား?'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF5D4037),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              s.t('那么现在，告诉我你的心情吧',
                  'So now, tell me how you feel',
                  'ဒီတော့ အခု၊ မင်းရဲ့ ခံစားချက်ကို ပြောပြပါ'),
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF8D6E63),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            // 毛线帽女孩形象
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/bunny_avatar.png',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            // 开始按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onStart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kCaramel,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  s.t('好的这就开始', "Okay, let's start", 'ကောင်းပြီ စလိုက်မယ်'),
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.type == 'error') {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEDEA),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 18, color: Color(0xFFD2604A)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message.text,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFFB4503C),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final isUser = message.isUser;
    if (message.isCard) {
      final tea = seedTea.firstWhere(
        (t) => t.id == message.teaId,
        orElse: () => seedTea.first,
      );
      return Align(
        alignment: Alignment.centerLeft,
        child: GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TeaDetailPage(tea: tea)),
            );
          },
          child: Container(
            width: 232,
            margin: const EdgeInsets.only(left: 44, bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF0E4D8)),
            ),
            child: Row(
              children: [
                Hero(
                  tag: 'tea-${tea.id}',
                  child: Material(
                    color: Colors.transparent,
                    child: Text(tea.emoji, style: const TextStyle(fontSize: 30)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teaName(tea, context.s),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sugarText(tea.sugar, context.s),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF9A8577),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
        ),
      );
    }

    // 「更多推荐奶茶」按钮
    if (message.type == 'more') {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(left: 44, bottom: 12),
          child: TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HomeShell(initialIndex: 0)),
              );
            },
            icon: const Icon(Icons.local_cafe_outlined, size: 16),
            label: Text(message.text),
            style: TextButton.styleFrom(
              foregroundColor: kCaramel,
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 260),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? kCaramel : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isUser ? null : Border.all(color: const Color(0xFFF0E4D8)),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.6,
            color: isUser ? Colors.white : const Color(0xFF3E2E24),
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          context.s.t('正在输入…', 'typing…', 'ရိုက်နေသည်…'),
          style: const TextStyle(fontSize: 12.5, color: Color(0xFF9A8577)),
        ),
      ),
    );
  }
}

class _MoodBar extends StatelessWidget {
  const _MoodBar({required this.moods, required this.onPick});

  final List<(String, String, String)> moods;
  final void Function(String, String, String) onPick;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: moods.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final m = moods[i];
          return ActionChip(
            avatar: Text(m.$1, style: const TextStyle(fontSize: 14)),
            label: Text(m.$2, style: const TextStyle(fontSize: 12)),
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFF0E4D8)),
            onPressed: () => onPick(m.$3, m.$2, m.$1),
          );
        },
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Row(
        children: [
          // 兔兔形象（戴白帽女孩）
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFF0E4D8), width: 2),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/bunny_avatar.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: context.s.t(
                  '和小张说说今天吧…',
                  'Tell Xiao Zhang about your day…',
                  'ယနေ့အကြောင်း ယုန်လေးနှင့် ပြောပါ…',
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: onSend,
            icon: const Icon(Icons.arrow_upward_rounded),
          ),
        ],
      ),
    );
  }
}
