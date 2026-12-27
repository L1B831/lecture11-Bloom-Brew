import 'dart:math';

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/api.dart';
import '../data/local_store.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../data/tea_text.dart';
import '../l10n/app_strings.dart';

/// 奶茶书信：异步生成一张明信片，加载时骨架屏，成功后淡入。
/// 知识点：第 11 章异步请求与错误处理、第 8 章动画、第 10 章本地保存。
class PostcardPage extends StatefulWidget {
  const PostcardPage({super.key, this.tea});
  final MilkTea? tea;

  @override
  State<PostcardPage> createState() => _PostcardPageState();
}

class _PostcardPageState extends State<PostcardPage> {
  Future<Postcard>? _future;
  bool _saved = false;
  bool _opened = false; // 明信片是否已拆开（初始封住）

  static List<String> _bodiesFor(AppStrings s, MilkTea tea) {
    // 根据奶茶的 mood 生成契合的寄语
    final mood = tea.mood;
    final moodBodies = {
      'sad': [
        s.t('今天把烦恼折成一只小船，放进${tea.name}里，看它慢慢化开。',
            'Today I folded my worries into a little boat and set it in ${tea.name}, watching them melt away.',
            'ယနေ့ စိုးရိမ်မှုများကို လှေငယ်တစ်စီး ခေါက်ပြီး ${tea.name}ထဲ ချထားလိုက်တယ်။'),
        s.t('如果日子有点苦，就给自己加一勺糖，不必等谁批准。',
            'If the day tastes bitter, add yourself a spoon of sugar — no permission needed.',
            'ဘဝက နည်းနည်း ခါးနေရင် ကိုယ့်အတွက် သကြားတစ်ဇွန်း ထည့်လိုက်ပါ။'),
      ],
      'tired': [
        s.t('慢一点也没关系，你已经走了很远，剩下的路，我陪你走。',
            "It's okay to slow down — you've come far. I'll walk the rest with you.",
            'နှေးနှေးသွားလျှင်လည်း ရပါတယ်၊ သင်အဝေးကြီး လျှောက်လာခဲ့ပြီ။'),
        s.t('愿你推开门时，总有一杯${tea.name}，刚好是你喜欢的温度。',
            'May there always be a cup of ${tea.name} behind the door — just the temperature you like.',
            'တံခါးဖွင့်လိုက်တိုင်း ${tea.name} တစ်ခွက် အမြဲရှိပါစေ။'),
      ],
      'anxious': [
        s.t('把说不出口的话写在杯壁上，热气会替你念给夜空听。',
            'Write the unsaid words on the cup — the steam will read them to the night sky.',
            'မပြောနိုင်တဲ့ စကားတွေကို ခွက်နံရံပေါ် ရေးထားပါ။'),
        s.t('风从蓝花楹的树梢吹过来，落了几片在你肩上，是今天的小礼物。',
            'The wind came down from the jacaranda tips and left a few petals on your shoulder.',
            'ဂျာကာရန်ဒါ သစ်ကိုင်းထက်မှ လေတိုက်လာပြီး သင့်ပခုံးပေါ် ပွင့်ချပ်အနည်းငယ် ကျခဲ့တယ်။'),
      ],
      'happy': [
        s.t('今天的阳光很暖，${tea.name}也很甜，像你的心情一样。',
            "Today's sun is warm, and ${tea.name} is sweet — just like your mood.",
            'ဒီနေ့ နေရောင်က နွေးထွေးပြီး ${tea.name}လေးက ချိုမြိန်ပါတယ်။'),
        s.t('愿你推开门时，总有一杯热的东西，刚好是你喜欢的温度。',
            'May there always be something warm behind the door — just the temperature you like.',
            'တံခါးဖွင့်လိုက်တိုင်း သင်ကြိုက်တဲ့ အပူချိန်နဲ့ ပူပူနွေးနွေး တစ်ခွက် အမြဲရှိပါစေ။'),
      ],
      'calm': [
        s.t('如果日子有点苦，就给自己加一勺糖，不必等谁批准。',
            'If the day tastes bitter, add yourself a spoon of sugar — no permission needed.',
            'ဘဝက နည်းနည်း ခါးနေရင် ကိုယ့်အတွက် သကြားတစ်ဇွန်း ထည့်လိုက်ပါ။'),
        s.t('风从蓝花楹的树梢吹过来，落了几片在你肩上，是今天的小礼物。',
            'The wind came down from the jacaranda tips and left a few petals on your shoulder.',
            'ဂျာကာရန်ဒါ သစ်ကိုင်းထက်မှ လေတိုက်လာပြီး သင့်ပခုံးပေါ် ပွင့်ချပ်အနည်းငယ် ကျခဲ့တယ်။'),
      ],
      'excited': [
        s.t('今天的开心，值得一杯${tea.name}来庆祝。',
            "Today's joy deserves a cup of ${tea.name} to celebrate.",
            'ဒီနေ့ ပျော်ရွှင်မှုဟာ ${tea.name} တစ်ခွက်နဲ့ ဂုဏ်ပြုထိုက်ပါတယ်။'),
        s.t('愿你推开门时，总有一杯热的东西，刚好是你喜欢的温度。',
            'May there always be something warm behind the door — just the temperature you like.',
            'တံခါးဖွင့်လိုက်တိုင်း သင်ကြိုက်တဲ့ အပူချိန်နဲ့ ပူပူနွေးနွေး တစ်ခွက် အမြဲရှိပါစေ။'),
      ],
    };
    return moodBodies[mood] ?? moodBodies['calm']!;
  }

  @override
  void initState() {
    super.initState();
    // 不自动生成，等用户点击「写这封信」
  }

  Postcard _buildPostcard(AppStrings s) {
    final rand = Random();
    final tea = widget.tea ?? seedTea[rand.nextInt(seedTea.length)];
    final bodies = _bodiesFor(s, tea);
    final now = DateTime.now();
    return Postcard(
      id: 'p${now.millisecondsSinceEpoch}',
      body: bodies[rand.nextInt(bodies.length)],
      sign: 'Bloom & Brew',
      date: '${now.year}.${now.month.toString().padLeft(2, '0')}.'
          '${now.day.toString().padLeft(2, '0')}',
      teaName: tea.name,
    );
  }

  void _generate() {
    final s = context.s;
    setState(() {
      _saved = false;
      _future = MockApi.request(
        () => _buildPostcard(s),
        delay: const Duration(milliseconds: 1200),
      );
    });
  }

  Future<void> _save(Postcard card) async {
    await LocalStore.instance.savePostcard(card);
    if (!mounted) return;
    final s = context.s;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.t(
          '明信片已夹进小木盒',
          'Postcard tucked into the wooden box',
          'ပို့စကတ်ကို သစ်သားသေတ္တာထဲ ထည့်ပြီးပါပြီ',
        )),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('奶茶书信', 'Milk Tea Postcard', 'လက်ဖက်ရည် ပို့စကတ်')),
        actions: [
          if (_opened)
            IconButton(
              tooltip: s.t('再写一张', 'Write another', 'နောက်တစ်ခု ရေးရန်'),
              onPressed: _generate,
              icon: const Icon(Icons.autorenew_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: !_opened
          ? _SealedPostcard(
              tea: widget.tea,
              onWrite: () {
                setState(() => _opened = true);
                _generate();
              },
            )
          : Column(
              children: [
                // 小字：写一封只给今天看的信
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    s.t('写一封只给今天看的信',
                        'Write a letter only for today',
                        'ဒီနေ့အတွက်သာ စာတစ်စောင် ရေးပါ'),
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                // 心情场景框框
                if (widget.tea != null)
                  _MoodSceneBox(tea: widget.tea!),
                Expanded(
                  child: FutureBuilder<Postcard>(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const _Skeleton();
                      }
                      if (snapshot.hasError) {
                        final err = snapshot.error;
                        return _Error(
                          message: err is NetError
                              ? s.netError(err.type)
                              : s.t(
                                  '生成失败了，再试一次',
                                  'Could not write one — try again.',
                                  'မရေးနိုင်ပါ — ထပ်ကြိုးစားပါ။',
                                ),
                          onRetry: _generate,
                        );
                      }
                      final card = snapshot.data!;
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        children: [
                          TweenAnimationBuilder<double>(
                            key: ValueKey(card.id),
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 650),
                            curve: Curves.easeOut,
                            builder: (context, v, child) => Opacity(
                              opacity: v,
                              child: Transform.translate(
                                offset: Offset(0, 18 * (1 - v)),
                                child: child,
                              ),
                            ),
                            child: _PostcardView(card: card),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _generate,
                                  child: Text(s.t('换一张', 'Another', 'တစ်ခု ထပ်ရယူ')),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton(
                                  onPressed: _saved ? null : () => _save(card),
                                  child: Text(_saved
                                      ? s.t('已收藏', 'Saved', 'သိမ်းပြီး')
                                      : s.t('收进木盒', 'Keep it', 'သေတ္တာထဲ ထည့်')),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            s.t(
                              '每一杯奶茶都附一张手写小卡，喝完记得带走。',
                              'Every cup comes with a handwritten card — remember to take it with you.',
                              'လက်ဖက်ရည် တစ်ခွက်တိုင်း လက်ရေးကတ်ငယ် တစ်ခု ပါသည်။',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

/// 封住的明信片：初始状态，看不到内容，点击「拆开信封」后才拆开
class _SealedPostcard extends StatelessWidget {
  const _SealedPostcard({required this.tea, required this.onWrite});
  final MilkTea? tea;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        // 小字：写一封只给今天看的信
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            s.t('写一封只给今天看的信',
                'Write a letter only for today',
                'ဒီနေ့အတွက်သာ စာတစ်စောင် ရေးပါ'),
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        // 心情场景框框
        if (tea != null) _MoodSceneBox(tea: tea!),
        const SizedBox(height: 16),
        // 封住的明信片卡片
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFCF6),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: kCaramel.withValues(alpha: 0.35)),
            boxShadow: [
              BoxShadow(
                color: kCaramel.withValues(alpha: 0.14),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 邮票装饰
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  width: 46,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4E7D8),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: kCaramel.withValues(alpha: 0.5),
                      width: 1.2,
                    ),
                  ),
                  child: const Center(
                    child: Text('🪻', style: TextStyle(fontSize: 22)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // 封住的内容
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1EAE1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFD7C9B8),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.mail_outline_rounded,
                        size: 36,
                        color: kCaramel.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.t('这封信还没拆开', 'This letter is still sealed', 'ဒီစာကို မဖွယ်ရသေးပါ'),
                        style: TextStyle(
                          fontSize: 13,
                          color: kCaramel.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // 拆开信封按钮
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onWrite,
                  icon: const Icon(Icons.mark_email_unread_rounded, size: 20),
                  label: Text(s.t('拆开信封', 'Open the envelope', 'စာအိတ် ဖွယ်ရန်')),
                  style: FilledButton.styleFrom(
                    backgroundColor: kCaramel,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 心情场景框框：根据奶茶心情显示对应的小场景
class _MoodSceneBox extends StatelessWidget {
  const _MoodSceneBox({required this.tea});
  final MilkTea tea;

  @override
  Widget build(BuildContext context) {
    final mood = tea.mood;
    final (String emoji, String label) = switch (mood) {
      'sad' => ('🌧️', '下雨天，躲在屋檐下喝杯热的'),
      'tired' => ('🌙', '深夜加班后，一盏暖灯一杯热饮'),
      'anxious' => ('🍃', '风从蓝花楹树梢吹过，几片花瓣落下'),
      'happy' => ('☀️', '阳光正好，适合出去走走'),
      'calm' => ('🍵', '安静的下午，慢慢喝一杯茶'),
      'excited' => ('🎉', '今天值得庆祝，开杯好喝的'),
      _ => ('🪻', '蓝花楹树下的小角落'),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF6EF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kCaramel.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B4B36),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 明信片卡片：宣纸底 + 虚线边框 + 左上角邮编小框 + 右上角邮票 + 手写体寄语。
class _PostcardView extends StatelessWidget {
  const _PostcardView({required this.card});

  final Postcard card;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF6),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: kCaramel.withValues(alpha: 0.14),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            // 虚线边框
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: kCaramel.withValues(alpha: 0.5),
                width: 1.2,
                style: BorderStyle.solid,
              ),
            ),
            child: Stack(
              children: [
                // 左上角：6个邮政编码小框
                Positioned(
                  top: 14,
                  left: 14,
                  child: Row(
                    children: List.generate(6, (i) {
                      return Container(
                        width: 16,
                        height: 20,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: kCaramel.withValues(alpha: 0.4),
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    }),
                  ),
                ),
                // 右上角：邮票
                Positioned(
                  top: 14,
                  right: 14,
                  child: Container(
                    width: 46,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4E7D8),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: kCaramel.withValues(alpha: 0.5),
                        width: 1.2,
                      ),
                    ),
                    child: const Center(
                      child: Text('🪻', style: TextStyle(fontSize: 22)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 50, 24, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bloom & Brew',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 17,
                          fontStyle: FontStyle.italic,
                          letterSpacing: 0.6,
                          color: kCaramel,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 34,
                        height: 1.6,
                        color: kCaramel.withValues(alpha: 0.45),
                      ),
                      const SizedBox(height: 26),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            card.body,
                            style: const TextStyle(
                              fontSize: 15.5,
                              height: 2.0,
                              letterSpacing: 0.5,
                              color: Color(0xFF4E3A2C),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.local_cafe_outlined,
                            size: 14,
                            color: kCaramel.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            teaNameFromZh(card.teaName, context.s),
                            style: TextStyle(
                              fontSize: 11.5,
                              color: kCaramel.withValues(alpha: 0.9),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            card.date,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9A8577),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '—— ${card.sign}',
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF7B5B43),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 骨架屏：等待生成时用灰块占位，避免页面跳动。
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: const Color(0xFFF1EAE1),
            borderRadius: BorderRadius.circular(6),
          ),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFBF6EF),
                borderRadius: BorderRadius.circular(18),
              ),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(120, 16),
                  const SizedBox(height: 34),
                  bar(double.infinity, 13),
                  const SizedBox(height: 14),
                  bar(double.infinity, 13),
                  const SizedBox(height: 14),
                  bar(200, 13),
                  const Spacer(),
                  bar(90, 12),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: bar(double.infinity, 46)),
              const SizedBox(width: 12),
              Expanded(child: bar(double.infinity, 46)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Error extends StatelessWidget {
  const _Error({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mail_outline_rounded,
                size: 44, color: Color(0xFFB4503C)),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF8A6A58)),
            ),
            const SizedBox(height: 18),
            FilledButton.tonal(
              onPressed: onRetry,
              child: Text(context.s.t('重新生成', 'Try again', 'ထပ်မံ ရေးသား')),
            ),
          ],
        ),
      ),
    );
  }
}
