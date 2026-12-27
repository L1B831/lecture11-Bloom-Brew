import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 全局状态：主题模式与语言，使用 SharedPreferences 持久化。
/// 知识点：第 8 章 Provider 状态管理 + 第 10 章键值存储。
class AppState extends ChangeNotifier {
  static const _kTheme = 'app_theme_mode';
  static const _kLocale = 'app_locale';

  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('zh');

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;

  Future<void> init() async {
    final sp = await SharedPreferences.getInstance();

    final theme = sp.getString(_kTheme);
    if (theme != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => ThemeMode.light,
      );
    }

    final lang = sp.getString(_kLocale);
    if (lang != null) _locale = Locale(lang);

    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kTheme, mode.name);
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kLocale, locale.languageCode);
  }
}
