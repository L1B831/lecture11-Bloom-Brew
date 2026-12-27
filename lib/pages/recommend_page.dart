import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../data/tea_text.dart';
import '../l10n/app_strings.dart';
import 'tea_detail_page.dart';

/// 推荐奶茶：FutureBuilder 三态 + 下拉刷新 + 上拉分页 + Hero 转场。
/// 知识点：第 11 章三态渲染 / 刷新 / 分页，第 9 章 Hero。
class RecommendPage extends StatefulWidget {
  const RecommendPage({super.key});

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage> {
  late Future<List<MilkTea>> _future;
  final ScrollController _scroll = ScrollController();
  int _visible = 12;  // 显示全部 12 杯
  bool _loadingMore = false;

  @override
  void initState() {
    super.initState();
    _future = MockApi.fetchAll();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final nearBottom =
        _scroll.position.pixels >= _scroll.position.maxScrollExtent - 160;
    if (nearBottom && !_loadingMore) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    final data = await _future;
    if (_visible >= data.length) return;
    setState(() => _loadingMore = true);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() {
      _visible = (_visible + 3).clamp(0, data.length);
      _loadingMore = false;
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _visible = 3;
      _future = MockApi.fetchAll();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: kCaramel,
      onRefresh: _refresh,
      child: FutureBuilder<List<MilkTea>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _Centered(
              child: CircularProgressIndicator(color: kCaramel),
            );
          }
          if (snapshot.hasError) {
            return _ErrorView(
              error: snapshot.error!,
              onRetry: () => setState(() => _future = MockApi.fetchAll()),
            );
          }
          final data = snapshot.data ?? const <MilkTea>[];
          if (data.isEmpty) {
            return _Centered(
              child: Text(context.s.t(
                '今天没有匹配的奶茶，换个心情试试',
                'No teas match today — try another mood.',
                'ယနေ့ ကိုက်ညီသော လက်ဖက်ရည် မရှိပါ၊ စိတ်ခံစားချက် ပြောင်းကြည့်ပါ',
              )),
            );
          }
          final shown = data.take(_visible).toList();
          return ListView.separated(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            itemCount: shown.length + 2,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              if (index == 0) return const _Intro();
              if (index == shown.length + 1) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: _loadingMore
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: kCaramel,
                            ),
                          )
                        : Text(
                            _visible >= data.length
                                ? context.s.t('已经到底啦', 'That is all for now', 'အားလုံး ပြသွားပါပြီ')
                                : context.s.t('继续下滑加载更多', 'Scroll for more', 'ထပ်ဆွဲချပြီး ထပ်ကြည့်ပါ'),
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                  ),
                );
              }
              final tea = shown[index - 1];
              return _TeaCard(tea: tea);
            },
          );
        },
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.s.t('一杯刚好的甜', 'Just the right sweetness', 'ချိုမြိန်မှု အတိအကျ တစ်ခွက်'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF3E2E24),
              ),
        ),
        const SizedBox(height: 6),
        Text(
          context.s.t(
            '根据你今天的心情，挑了几杯',
            'A few picks for the mood you are in today',
            'ယနေ့ သင့်စိတ်ခံစားချက်အရ အနည်းငယ် ရွေးပေးထားပါတယ်',
          ),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _TeaCard extends StatelessWidget {
  const _TeaCard({required this.tea});

  final MilkTea tea;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => TeaDetailPage(tea: tea)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'tea-${tea.id}',
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: kCaramel.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(tea.emoji, style: const TextStyle(fontSize: 34)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teaName(tea, context.s),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      teaFlavor(tea, context.s),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _Tag(text: sugarText(tea.sugar, context.s)),
                        const SizedBox(width: 6),
                        _Tag(text: '${tea.kcal} kcal'),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: kCaramel.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, color: kCaramel),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final type = error is NetError ? (error as NetError).type : null;
    final icon = switch (type) {
      NetErrorType.offline => Icons.wifi_off_rounded,
      NetErrorType.timeout => Icons.timer_outlined,
      NetErrorType.business => Icons.cloud_off_rounded,
      null => Icons.error_outline,
    };
    final message =
        type == null ? error.toString() : context.s.netError(type);
    return ListView(
      children: [
        const SizedBox(height: 120),
        Icon(icon, size: 48, color: Theme.of(context).colorScheme.error),
        const SizedBox(height: 16),
        Center(
          child: Text(
            message,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: FilledButton.tonal(
            onPressed: onRetry,
            child: Text(context.s.t('重新推荐', 'Recommend again', 'ထပ်မံ အကြံပြု')),
          ),
        ),
      ],
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Center(child: child),
        ),
      ],
    );
  }
}
