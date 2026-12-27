import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/local_store.dart';
import '../data/models.dart';
import '../data/tea_text.dart';
import '../l10n/app_strings.dart';

/// 小木盒：显示用户之前收进去的所有明信片。
/// 知识点：第 10 章 SharedPreferences 读取列表、第 7 章路由。
class WoodenBoxPage extends StatefulWidget {
  const WoodenBoxPage({super.key});

  @override
  State<WoodenBoxPage> createState() => _WoodenBoxPageState();
}

class _WoodenBoxPageState extends State<WoodenBoxPage> {
  List<Postcard> _cards = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cards = await LocalStore.instance.loadPostcards();
    if (!mounted) return;
    setState(() {
      _cards = cards;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('小木盒', 'Wooden Box', 'သစ်သားသေတ္တာ')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kCaramel))
          : _cards.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 46,
                          color: Theme.of(context).colorScheme.outlineVariant),
                      const SizedBox(height: 14),
                      Text(
                        s.t('小木盒还空着', 'The wooden box is still empty', 'သစ်သားသေတ္တာ လွတ်နေပါသေးတယ်'),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.t('拆开一张明信片后，点「收进木盒」就能存到这里',
                            'After opening a postcard, tap "Keep it" to save it here',
                            'ပို့စကတ်တစ်ခု ဖွယ်ပြီး "သိမ်းဆည်း" ကို နှိပ်ရင် ဒီမှာ သိမ်းမှာပါ'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  itemCount: _cards.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, i) {
                    final card = _cards[i];
                    return _PostcardBoxItem(card: card);
                  },
                ),
    );
  }
}

/// 木盒里的单张明信片卡片
class _PostcardBoxItem extends StatelessWidget {
  const _PostcardBoxItem({required this.card});

  final Postcard card;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kCaramel.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: kCaramel.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶部：店名 + 日期
          Row(
            children: [
              const Text(
                'Bloom & Brew',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: kCaramel,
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
          // 寄语正文
          Text(
            card.body,
            style: const TextStyle(
              fontSize: 13,
              height: 1.8,
              color: Color(0xFF4E3A2C),
            ),
          ),
          const SizedBox(height: 10),
          // 底部：奶茶名 + 签名
          Row(
            children: [
              Icon(
                Icons.local_cafe_outlined,
                size: 12,
                color: kCaramel.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 4),
              Text(
                teaNameFromZh(card.teaName, s),
                style: TextStyle(
                  fontSize: 11,
                  color: kCaramel.withValues(alpha: 0.9),
                ),
              ),
              const Spacer(),
              Text(
                '—— ${card.sign}',
                style: const TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF7B5B43),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
