/// 第8课：奶茶数据模型与 JSON
/// 把 Map<String, String> 换成强类型 Tea 类，支持 fromJson/toJson
class Tea {
  final String name;
  final String brand;
  final int kcal;
  final String mood; // 适合的心情

  const Tea({
    required this.name,
    required this.brand,
    required this.kcal,
    required this.mood,
  });

  // 第8课：JSON 序列化（模拟从服务器返回的 JSON）
  factory Tea.fromJson(Map<String, dynamic> json) {
    return Tea(
      name: json['name'] as String,
      brand: json['brand'] as String,
      kcal: json['kcal'] as int,
      mood: json['mood'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'brand': brand,
        'kcal': kcal,
        'mood': mood,
      };
}

/// 模拟服务器返回的 JSON 数据
const List<Map<String, dynamic>> teaJsonList = [
  {'name': '生椰拿铁', 'brand': '瑞幸', 'kcal': 179, 'mood': 'sad'},
  {'name': '橙C美式', 'brand': '瑞幸', 'kcal': 120, 'mood': 'happy'},
  {'name': '焦糖玛奇朵', 'brand': '星巴克', 'kcal': 250, 'mood': 'calm'},
  {'name': '抹茶拿铁', 'brand': '星巴克', 'kcal': 200, 'mood': 'tired'},
  {'name': '多肉葡萄', 'brand': '喜茶', 'kcal': 280, 'mood': 'tired'},
  {'name': '芝芝莓莓', 'brand': '喜茶', 'kcal': 220, 'mood': 'anxious'},
  {'name': '豆乳玉麒麟', 'brand': '茶百道', 'kcal': 310, 'mood': 'sad'},
  {'name': '杨枝甘露', 'brand': '茶百道', 'kcal': 260, 'mood': 'excited'},
];
