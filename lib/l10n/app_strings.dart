import 'package:flutter/widgets.dart';

import '../data/api.dart';

/// 轻量三语方案：把「中 / 英 / 缅」三份文案并排写在调用处。
/// 用法：`context.s.t('中文', 'English', 'မြန်မာ')`
/// 知识点：第 5 章国际化与资源、Locale 跟随系统、Provider 切换语言。
class AppStrings {
  const AppStrings(this.code);

  final String code;

  static AppStrings of(BuildContext context) {
    return AppStrings(Localizations.localeOf(context).languageCode);
  }

  /// 按当前语言取三份文案中的一份。
  String t(String zh, String en, String my) {
    return switch (code) {
      'en' => en,
      'my' => my,
      _ => zh,
    };
  }

  /// 网络错误三分类的本地化文案。
  String netError(NetErrorType type) {
    return switch (type) {
      NetErrorType.offline =>
        t('网络好像断了，检查一下连接', 'Looks offline. Check your connection.', 'ကွန်ရက် ပြတ်တောက်နေပုံရသည်။ ချိတ်ဆက်မှုကို စစ်ကြည့်ပါ။'),
      NetErrorType.timeout =>
        t('请求超时，稍后再试试', 'The request timed out. Try again shortly.', 'တောင်းဆိုမှု အချိန်ကုန်သွားသည်။ ခဏနေရင် ထပ်ကြိုးစားပါ။'),
      NetErrorType.business =>
        t('服务开小差了，请稍后重试', 'The service is taking a break. Try again later.', 'ဝန်ဆောင်မှု ခေတ္တရပ်နေသည်။ နောက်မှ ထပ်ကြိုးစားပါ။'),
    };
  }
}

extension AppStringsContext on BuildContext {
  AppStrings get s => AppStrings.of(this);
}
