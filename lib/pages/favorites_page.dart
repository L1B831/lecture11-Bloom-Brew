import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/local_store.dart';
import '../data/seed.dart';
import '../data/tea_text.dart';
import '../l10n/app_strings.dart';
import 'tea_detail_page.dart';

/// 我的收藏：从 SharedPreferences 读 id 列表，长按或点删除。
/// 知识点：第 7 章 ListView、第 8 章手势、第 10 章键值存储。
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> with AutomaticKeepAliveClientMixin {
  List<String> _ids = [];
  bool _loading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 每次页面可见时刷新收藏列表
    _load();
  }

  Future<void> _load() async {
    final ids = await LocalStore.instance.loadFavorites();
    if (!mounted) return;
    setState(() {
      _ids = ids;
      _loading = false;
    });
  }

  Future<void> _remove(String id) async {
    await LocalStore.instance.toggleFavorite(id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: kCaramel));
    }

    final teas = seedTea.where((t) => _ids.contains(t.id)).toList();

    if (teas.isEmpty) {
      final s = context.s;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border,
                size: 46,
                color: Theme.of(context).colorScheme.outlineVariant),
            const SizedBox(height: 14),
            Text(
              s.t('还没有收藏的奶茶', 'No saved teas yet', 'သိမ်းဆည်းထားသော လက်ဖက်ရည် မရှိပါ'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              s.t(
                '在推荐页点开一杯，右上角点心关注',
                'Open a cup on the Teas tab and tap the heart at the top right.',
                'အကြံပြုစာမျက်နှာတွင် တစ်ခွက်ဖွင့်ပြီး ညာဘက်အပေါ်ထောင့် နှလုံးကို နှိပ်ပါ',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: teas.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final tea = teas[i];
        return Dismissible(
          key: ValueKey(tea.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD9D2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.delete_outline, color: Color(0xFFC0553F)),
          ),
          onDismissed: (_) => _remove(tea.id),
          child: Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TeaDetailPage(tea: tea)),
                );
              },
              leading: Text(tea.emoji, style: const TextStyle(fontSize: 28)),
              title: Text(
                teaName(tea, context.s),
                style:
                    const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                teaFlavor(tea, context.s),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.favorite, size: 20, color: kBlush),
                onPressed: () => _remove(tea.id),
              ),
            ),
          ),
        );
      },
    );
  }
}
