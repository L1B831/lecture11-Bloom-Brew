import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/app_state.dart';
import '../app/theme.dart';
import '../data/api.dart';
import '../data/local_store.dart';
import '../l10n/app_strings.dart';

/// 设置：主题、语言、网络场景、数据管理、开发者选项。
/// 知识点：第 5 章主题与资源、第 8 章状态管理、第 10 章本地存储。
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _versionTaps = 0;
  NetworkMode _mode = MockApi.mode;

  Future<void> _onVersionTap() async {
    _versionTaps++;
    if (_versionTaps >= 7) {
      _versionTaps = 0;
      await _showDeveloperOptions();
    } else if (_versionTaps >= 4) {
      if (!mounted) return;
      final s = context.s;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.t(
            '再点 ${7 - _versionTaps} 次进入开发者选项',
            '${7 - _versionTaps} more taps for developer options',
            'developer options အတွက် ${7 - _versionTaps} ချက် ထပ်နှိပ်ပါ',
          )),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 900),
        ),
      );
    }
  }

  Future<void> _showDeveloperOptions() async {
    final s = context.s;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(s.t('开发者选项', 'Developer options', 'developer options')),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.t('数据库版本迁移记录', 'Database migration log', 'ဒေတာဘေ့စ် အဆင့်မြှင့်မှု မှတ်တမ်း'),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                if (LocalStore.migrationLogs.isEmpty)
                  Text(
                    s.t(
                      '本次启动未触发迁移（数据库已是最新版本）',
                      'No migration this launch (database is up to date).',
                      'ဤတစ်ကြိမ် အဆင့်မမြှင့်ခဲ့ပါ (ဒေတာဘေ့စ် နောက်ဆုံးဗားရှင်း ဖြစ်သည်)။',
                    ),
                    style: const TextStyle(fontSize: 12),
                  )
                else
                  ...LocalStore.migrationLogs.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '· $e',
                        style: const TextStyle(fontSize: 12, height: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.s.t('知道了', 'Got it', 'သိပြီးပါပြီ')),
            ),
          ],
        );
      },
    );
  }

  Future<void> _clearAll() async {
    final s = context.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.t('清空所有数据', 'Clear all data', 'ဒေတာအားလုံး ရှင်းလင်းရန်')),
        content: Text(s.t(
          '聊天记录、收藏与摄入记录都会被删除，无法恢复。',
          'Chats, favorites and drink logs will be deleted permanently.',
          'စကားပြောမှတ်တမ်း၊ သိမ်းဆည်းမှုနှင့် သောက်သုံးမှုမှတ်တမ်းများ အပြီးဖျက်သွားမည်။',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(s.t('取消', 'Cancel', 'မလုပ်တော့')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(s.t('确认清空', 'Clear', 'ရှင်းလင်းမည်')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await LocalStore.instance.clearAll();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.t('已清空', 'Cleared', 'ရှင်းလင်းပြီးပါပြီ')),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = context.s;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        _SectionTitle(s.t('外观', 'Appearance', 'အသွင်အပြင်')),
        _CardBlock(
          children: [
            _RowLabel(
              icon: Icons.palette_outlined,
              text: s.t('主题模式', 'Theme', 'အပြင်အဆင်'),
            ),
            const SizedBox(height: 10),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(s.t('跟随系统', 'System', 'စနစ်အတိုင်း')),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(s.t('浅色', 'Light', 'အလင်း')),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(s.t('深色', 'Dark', 'အမှောင်')),
                ),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (s) => state.setThemeMode(s.first),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionTitle(s.t('语言', 'Language', 'ဘာသာစကား')),
        _CardBlock(
          children: [
            _RowLabel(
              icon: Icons.translate_rounded,
              text: s.t('界面语言', 'Display language', 'မျက်နှာပြင် ဘာသာစကား'),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('简体中文'),
                  selected: state.locale.languageCode == 'zh',
                  onSelected: (_) => state.setLocale(const Locale('zh')),
                ),
                ChoiceChip(
                  label: const Text('English'),
                  selected: state.locale.languageCode == 'en',
                  onSelected: (_) => state.setLocale(const Locale('en')),
                ),
                ChoiceChip(
                  label: const Text('မြန်မာ'),
                  selected: state.locale.languageCode == 'my',
                  onSelected: (_) => state.setLocale(const Locale('my')),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              s.t(
                '语言切换已持久化，缅文需打包 Noto Sans Myanmar 字体',
                'Your choice is saved. Burmese needs the Noto Sans Myanmar font.',
                'ရွေးချယ်မှုကို သိမ်းထားသည်။ မြန်မာစာအတွက် Noto Sans Myanmar ဖောင့် လိုအပ်သည်။',
              ),
              style: const TextStyle(fontSize: 11, color: Color(0xFF9A8577)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionTitle(s.t('网络演示', 'Network demo', 'ကွန်ရက် သရုပ်ပြ')),
        _CardBlock(
          children: [
            _RowLabel(
              icon: Icons.network_check_rounded,
              text: s.t('模拟请求结果', 'Mock request result', 'တောင်းဆိုမှု ရလဒ် အတု'),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: NetworkMode.values.map((m) {
                final label = switch (m) {
                  NetworkMode.normal => s.t('正常', 'Normal', 'ပုံမှန်'),
                  NetworkMode.offline => s.t('断网', 'Offline', 'ကွန်ရက်ပြတ်'),
                  NetworkMode.timeout => s.t('超时', 'Timeout', 'အချိန်ကုန်'),
                  NetworkMode.business =>
                    s.t('业务错误', 'Server error', 'ဆာဗာ အမှား'),
                };
                return ChoiceChip(
                  label: Text(label),
                  selected: _mode == m,
                  onSelected: (_) {
                    setState(() => _mode = m);
                    MockApi.mode = m;
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 6),
            Text(
              s.t(
                '切换后去推荐页下拉刷新，可看到三种错误提示',
                'Then pull to refresh on the Teas tab to see the three error states.',
                'ပြီးရင် Teas စာမျက်နှာတွင် ဆွဲချပြီး အမှား သုံးမျိုးကို ကြည့်ပါ။',
              ),
              style: const TextStyle(fontSize: 11, color: Color(0xFF9A8577)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionTitle(s.t('AI 小助手', 'AI Assistant', 'AI လက်ထောက်')),
        _CardBlock(
          children: [
            Row(
              children: [
                Icon(Icons.smart_toy_outlined, size: 18, color: kCaramel),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.t('AI 小助手', 'AI Assistant', 'AI လက်ထောက်'),
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
                  ),
                ),
                Switch(
                  value: false,
                  onChanged: (v) {
                    if (v) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.t('此功能待接入', 'This feature is coming soon', 'ဒီလုပ်ဆောင်ချက် မကျရောက်သေးပါ')),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              s.t('开启后，小张会更懂你的心情',
                  'When enabled, Xiao Zhang will understand your mood better',
                  'ဖွင့်ထားရင် ယုန်လေး သင့်စိတ်ခံစားချက်ကို ပိုနားလည်ပါလိမ့်မယ်'),
              style: const TextStyle(fontSize: 11, color: Color(0xFF9A8577)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _SectionTitle(s.t('数据', 'Data', 'ဒေတာ')),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: Text(
              s.t('清空所有数据', 'Clear all data', 'ဒေတာအားလုံး ရှင်းလင်းရန်'),
              style: const TextStyle(fontSize: 14),
            ),
            subtitle: Text(
              s.t(
                '聊天记录 / 收藏 / 摄入记录',
                'Chats / Favorites / Drink log',
                'စကားပြောမှတ်တမ်း / သိမ်းဆည်းမှု / သောက်သုံးမှု',
              ),
              style: const TextStyle(fontSize: 11.5),
            ),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: _clearAll,
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: GestureDetector(
            onTap: _onVersionTap,
            child: Column(
              children: [
                const Text(
                  'Bloom & Brew',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: kCaramel,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'v1.0.0',
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF9A8577),
        ),
      ),
    );
  }
}

class _CardBlock extends StatelessWidget {
  const _CardBlock({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class _RowLabel extends StatelessWidget {
  const _RowLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: kCaramel),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
