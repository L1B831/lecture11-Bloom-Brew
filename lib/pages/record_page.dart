import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/local_store.dart';
import '../data/models.dart';
import '../data/tea_text.dart';
import '../l10n/app_strings.dart';

/// 摄入记录：日历打点 + 统计 + 最近记录。
/// 知识点：第 3 章集合统计、第 10 章 sqflite 条件查询、第 11 章三态渲染。
class RecordPage extends StatefulWidget {
  const RecordPage({super.key});

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  List<DrinkRecord> _records = [];
  bool _loading = true;
  int _highlighted = 0; // 0=本月杯数, 1=总热量, 2=总花费
  String? _selectedDay; // 用户选中的日期

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await LocalStore.instance.queryDrinks();
    if (!mounted) return;
    setState(() {
      _records = list;
      _loading = false;
    });
  }

  Future<void> _refresh() async {
    await _load();
  }

  /// 删除后直接从列表移除，不依赖 FutureBuilder 重新查询
  void _removeRecord(String id) {
    setState(() {
      _records.removeWhere((r) => r.id == id);
    });
    // 后台异步删除数据库
    LocalStore.instance.deleteDrink(id);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: kCaramel,
      onRefresh: _refresh,
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: kCaramel))
          : _Body(
              records: _records,
              onRemove: _removeRecord,
              highlighted: _highlighted,
              onHighlight: (i) => setState(() => _highlighted = i),
              selectedDay: _selectedDay,
              onDayTap: (key) => setState(() => _selectedDay = key),
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.records,
    required this.onRemove,
    required this.highlighted,
    required this.onHighlight,
    required this.selectedDay,
    required this.onDayTap,
  });

  final List<DrinkRecord> records;
  final void Function(String id) onRemove;
  final int highlighted;
  final void Function(int index) onHighlight;
  final String? selectedDay;
  final void Function(String dateKey) onDayTap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final now = DateTime.now();
    final prefix =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final monthRecords =
        records.where((r) => r.date.startsWith(prefix)).toList();

    final cups = monthRecords.length;
    final kcal = monthRecords.fold<int>(0, (s, r) => s + r.kcal);
    final spend = monthRecords.fold<double>(0, (s, r) => s + r.price);
    final days = monthRecords.map((r) => r.date).toSet();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => onHighlight(0),
                child: _Metric(
                  value: '$cups',
                  unit: s.t('杯', 'cups', 'ခွက်'),
                  label: s.t('本月喝了', 'This month', 'ဒီလ သောက်ခဲ့သည်'),
                  emphasized: highlighted == 0,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => onHighlight(1),
                child: _Metric(
                  value: '$kcal',
                  unit: 'kcal',
                  label: s.t('总热量', 'Total calories', 'စုစုပေါင်း ကယ်လိုရီ'),
                  emphasized: highlighted == 1,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => onHighlight(2),
                child: _Metric(
                  value: spend.toStringAsFixed(0),
                  unit: s.t('元', 'CNY', 'ယွမ်'),
                  label: s.t('总花费', 'Total spent', 'စုစုပေါင်း ကုန်ကျစရိတ်'),
                  emphasized: highlighted == 2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            child: _MonthCalendar(
              year: now.year,
              month: now.month,
              markedDays: days,
              selectedDay: selectedDay,
              onDayTap: onDayTap,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          s.t('最近记录', 'Recent', 'နောက်ဆုံး မှတ်တမ်း'),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        if (records.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Icon(Icons.local_cafe_outlined,
                    size: 44,
                    color: Theme.of(context).colorScheme.outlineVariant),
                const SizedBox(height: 12),
                Text(
                  s.t(
                    '还没有记录，去挑一杯吧',
                    'No records yet — go pick a cup.',
                    'မှတ်တမ်း မရှိသေးပါ၊ တစ်ခွက် ရွေးလိုက်ပါ',
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          ...records
              .take(20)
              .map((r) => _RecordTile(record: r, onRemove: onRemove)),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.value,
    required this.unit,
    required this.label,
    this.emphasized = false,
  });

  final String value;
  final String unit;
  final String label;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: emphasized ? kCaramel : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: emphasized ? null : Border.all(color: const Color(0xFFF0E4D8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: emphasized ? Colors.white : const Color(0xFF3E2E24),
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: TextStyle(
                    fontSize: 11,
                    color: emphasized
                        ? Colors.white70
                        : const Color(0xFF9A8577),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: emphasized ? Colors.white70 : const Color(0xFF9A8577),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.year,
    required this.month,
    required this.markedDays,
    required this.selectedDay,
    required this.onDayTap,
  });

  final int year;
  final int month;
  final Set<String> markedDays;
  final String? selectedDay;
  final void Function(String dateKey) onDayTap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final weekLabels = switch (s.code) {
      'en' => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      'my' => const ['တန', 'အင်း', 'ဗုဒ', 'ကြာ', 'သော', 'စနေ', 'နွေ'],
      _ => const ['一', '二', '三', '四', '五', '六', '日'],
    };
    final firstWeekday = DateTime(year, month, 1).weekday; // 1 = 周一
    final totalDays = DateTime(year, month + 1, 0).day;
    final today = DateTime.now();
    final daysCount = markedDays
        .where((d) => d.startsWith('$year-${month.toString().padLeft(2, '0')}'))
        .length;

    final cells = <Widget>[];
    for (var i = 1; i < firstWeekday; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var d = 1; d <= totalDays; d++) {
      final key =
          '$year-${month.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
      final marked = markedDays.contains(key);
      final isToday = today.year == year &&
          today.month == month &&
          today.day == d;
      final isSelected = selectedDay == key;
      cells.add(
        GestureDetector(
          onTap: () => onDayTap(key),
          child: Container(
            margin: const EdgeInsets.all(3),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected
                  ? kCaramel.withValues(alpha: 0.3)
                  : isToday
                      ? kCaramel
                      : marked
                          ? kCaramel.withValues(alpha: 0.14)
                          : Colors.transparent,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: kCaramel, width: 1.5)
                  : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$d',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: marked || isToday || isSelected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: isToday
                        ? Colors.white
                        : marked || isSelected
                            ? kCaramel
                            : const Color(0xFF7A6A5E),
                  ),
                ),
                if (marked && !isToday)
                  Positioned(
                    bottom: 4,
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: kCaramel,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.t('$year 年 $month 月', '$year / $month', '$year ခုနှစ် $month လ'),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              s.t(
                '共 $daysCount 天有记录',
                '$daysCount days logged',
                '$daysCount ရက် မှတ်တမ်းတင်ထားသည်',
              ),
              style: const TextStyle(fontSize: 11, color: Color(0xFF9A8577)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: weekLabels
              .map((w) => Expanded(
                    child: Center(
                      child: Text(
                        w,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFFB0A296),
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cells,
        ),
      ],
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record, required this.onRemove});

  final DrinkRecord record;
  final void Function(String id) onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: kCaramel.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text('🧋', style: TextStyle(fontSize: 20)),
        ),
        title: Text(
          teaNameFromZh(record.teaName, context.s),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${record.date} · ${sugarText(record.sugar, context.s)} · ${record.kcal} kcal',
          style: const TextStyle(fontSize: 11.5),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
          onPressed: () async {
            // 弹出确认对话框
            final confirm = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(context.s.t('删除这条记录？', 'Delete this record?', 'ဒီမှတ်တမ်းကို ဖျက်မလား?')),
                content: Text(teaNameFromZh(record.teaName, context.s)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text(context.s.t('取消', 'Cancel', 'မလုပ်တော့')),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: Text(context.s.t('删除', 'Delete', 'ဖျက်')),
                  ),
                ],
              ),
            );
            if (confirm == true) {
              // 直接从列表移除（立即刷新 UI）
              onRemove(record.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(context.s.t('已删除', 'Deleted', 'ဖျက်ပြီးပြီ')),
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            }
          },
        ),
      ),
    );
  }
}

class _ErrorRebuild extends StatelessWidget {
  const _ErrorRebuild({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 140),
        const Icon(Icons.error_outline, size: 44, color: Colors.redAccent),
        const SizedBox(height: 12),
        Center(
          child: Text(
            context.s.t('读取记录失败', 'Failed to load records', 'မှတ်တမ်း ဖတ်ရှုမှု မအောင်မြင်ပါ'),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton.tonal(
            onPressed: onRetry,
            child: Text(context.s.t('重试', 'Retry', 'ထပ်ကြိုးစား')),
          ),
        ),
      ],
    );
  }
}
