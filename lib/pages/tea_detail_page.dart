import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/local_store.dart';
import '../data/models.dart';
import '../data/tea_text.dart';
import '../l10n/app_strings.dart';
import 'postcard_page.dart';

/// 奶茶详情：Hero 共享元素 + 命名数据展示 + 写入本地记录。
/// 知识点：第 7 章路由跳转、第 9 章 Hero、第 10 章 sqflite 写入与 SharedPreferences 收藏。
class TeaDetailPage extends StatefulWidget {
  const TeaDetailPage({super.key, required this.tea});

  final MilkTea tea;

  @override
  State<TeaDetailPage> createState() => _TeaDetailPageState();
}

class _TeaDetailPageState extends State<TeaDetailPage> {
  bool _fav = false;

  @override
  void initState() {
    super.initState();
    _loadFav();
  }

  Future<void> _loadFav() async {
    final ids = await LocalStore.instance.loadFavorites();
    if (!mounted) return;
    setState(() => _fav = ids.contains(widget.tea.id));
  }

  Future<void> _toggleFav() async {
    // 先改 UI 再落盘，交互更跟手；失败时由 SharedPreferences 自行抛出。
    final added = await LocalStore.instance.toggleFavorite(widget.tea.id);
    if (!mounted) return;
    final s = context.s;
    setState(() => _fav = added);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(added
            ? s.t('已收藏这杯', 'Saved this one', 'ဒီတစ်ခွက်ကို သိမ်းပြီးပါပြီ')
            : s.t('已取消收藏', 'Removed from favorites', 'သိမ်းဆည်းမှုမှ ဖယ်ပြီးပါပြီ')),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final tea = widget.tea;
    final now = DateTime.now();
    final date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    await LocalStore.instance.insertDrink(
      DrinkRecord(
        id: 'r${now.millisecondsSinceEpoch}',
        teaName: tea.name,
        date: date,
        sugar: tea.sugar,
        kcal: tea.kcal,
        price: 18.0,
      ),
    );

    if (!context.mounted) return;
    // 直接跳奶茶书信页，不显示 SnackBar
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PostcardPage(tea: tea),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tea = widget.tea;
    final s = context.s;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('这杯是什么', 'About this cup', 'ဒီတစ်ခွက်က ဘာလဲ')),
        actions: [
          IconButton(
            tooltip: _fav
                ? s.t('取消收藏', 'Remove from favorites', 'သိမ်းဆည်းမှု ဖယ်ရန်')
                : s.t('收藏', 'Save', 'သိမ်းဆည်း'),
            onPressed: _toggleFav,
            icon: Icon(
              _fav ? Icons.favorite : Icons.favorite_outline,
              color: _fav ? kBlush : null,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          Center(
            child: Hero(
              tag: 'tea-${tea.id}',
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 148,
                  height: 148,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: kCaramel.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(36),
                  ),
                  child: Text(tea.emoji, style: const TextStyle(fontSize: 72)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              teaName(tea, s),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              teaFlavor(tea, s),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _Section(
            title: s.t('配方', 'Ingredients', 'ပါဝင်ပစ္စည်းများ'),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tea.recipe
                  .map((e) => Chip(
                        label: Text(ingredientText(e, s),
                            style: const TextStyle(fontSize: 12)),
                        backgroundColor: kCaramel.withValues(alpha: 0.08),
                        side: BorderSide.none,
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF3E9),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.format_quote_rounded,
                    size: 20, color: kCaramel),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    teaMeaning(tea, s),
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.7,
                      color: Color(0xFF6B4B36),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: s.t('糖分建议', 'Sugar level', 'သကြား အကြံပြုချက်'),
                  value: sugarText(tea.sugar, s),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: s.t('热量', 'Calories', 'ကယ်လိုရီ'),
                  value: '${tea.kcal} kcal',
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: FilledButton(
          onPressed: () => _choose(context),
          child: Text(s.t('就选这杯', 'Pick this cup', 'ဒီတစ်ခွက် ရွေးမယ်')),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0E4D8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
