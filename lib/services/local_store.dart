import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// 第10课：本地存储（SharedPreferences）
/// 把聊天记录、收藏的奶茶、明信片存到本地，下次打开还在
class LocalStore {
  static final LocalStore instance = LocalStore._();
  LocalStore._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // 聊天记录
  Future<void> saveChat(List<String> messages) async {
    await _prefs.setString('chat_history', jsonEncode(messages));
  }

  List<String> loadChat() {
    final raw = _prefs.getString('chat_history');
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<String>();
  }

  // 收藏的奶茶名
  Future<void> toggleFavorite(String teaName) async {
    final favs = loadFavorites();
    if (favs.contains(teaName)) {
      favs.remove(teaName);
    } else {
      favs.add(teaName);
    }
    await _prefs.setStringList('favorites', favs);
  }

  List<String> loadFavorites() {
    return _prefs.getStringList('favorites') ?? [];
  }

  // 已保存的明信片
  Future<void> savePostcard(String content) async {
    final cards = _prefs.getStringList('postcards') ?? [];
    cards.add(content);
    await _prefs.setStringList('postcards', cards);
  }

  List<String> loadPostcards() {
    return _prefs.getStringList('postcards') ?? [];
  }
}
