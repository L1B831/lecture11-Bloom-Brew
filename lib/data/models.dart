/// 数据模型层：包含严格解析与兜底解析两套入口。
/// 知识点：第 4 章 JSON 序列化、第 2 章空安全与可空处理。
class MilkTea {
  final String id;
  final String name;
  final String flavor;
  final List<String> recipe;
  final String meaning;
  final String mood;
  final String sugar;
  final int kcal;
  final String emoji;

  const MilkTea({
    required this.id,
    required this.name,
    required this.flavor,
    required this.recipe,
    required this.meaning,
    required this.mood,
    required this.sugar,
    required this.kcal,
    required this.emoji,
  });

  /// 严格版：字段缺失直接抛错，用于调试期发现接口问题。
  factory MilkTea.fromJson(Map<String, dynamic> json) {
    return MilkTea(
      id: json['id'] as String,
      name: json['name'] as String,
      flavor: json['flavor'] as String,
      recipe: (json['recipe'] as List).cast<String>(),
      meaning: json['meaning'] as String,
      mood: json['mood'] as String,
      sugar: json['sugar'] as String,
      kcal: json['kcal'] as int,
      emoji: json['emoji'] as String,
    );
  }

  /// 兜底版：任一字段缺失或类型不符都给默认值，用于线上数据。
  factory MilkTea.fromJsonSafe(Map<String, dynamic> json) {
    return MilkTea(
      id: _str(json['id']),
      name: _str(json['name'], fallback: '未命名奶茶'),
      flavor: _str(json['flavor']),
      recipe: (json['recipe'] is List)
          ? (json['recipe'] as List).map((e) => '$e').toList()
          : const [],
      meaning: _str(json['meaning']),
      mood: _str(json['mood']),
      sugar: _str(json['sugar'], fallback: '半糖'),
      kcal: _int(json['kcal']),
      emoji: _str(json['emoji'], fallback: '🧋'),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'flavor': flavor,
        'recipe': recipe,
        'meaning': meaning,
        'mood': mood,
        'sugar': sugar,
        'kcal': kcal,
        'emoji': emoji,
      };
}

class ChatMessage {
  final String id;
  final String sender; // user / bunny
  final String type; // text / card
  final String text;
  final String? teaId;
  final int ts;

  const ChatMessage({
    required this.id,
    required this.sender,
    required this.type,
    required this.text,
    this.teaId,
    required this.ts,
  });

  bool get isUser => sender == 'user';
  bool get isCard => type == 'card';

  factory ChatMessage.fromJsonSafe(Map<String, dynamic> json) {
    return ChatMessage(
      id: _str(json['id'], fallback: '${DateTime.now().microsecondsSinceEpoch}'),
      sender: _str(json['sender'], fallback: 'bunny'),
      type: _str(json['type'], fallback: 'text'),
      text: _str(json['text']),
      teaId: json['teaId'] == null ? null : _str(json['teaId']),
      ts: _int(json['ts']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sender': sender,
        'type': type,
        'text': text,
        'teaId': teaId,
        'ts': ts,
      };
}

class Postcard {
  final String id;
  final String body;
  final String sign;
  final String date;
  final String teaName;

  const Postcard({
    required this.id,
    required this.body,
    required this.sign,
    required this.date,
    required this.teaName,
  });

  factory Postcard.fromJsonSafe(Map<String, dynamic> json) {
    return Postcard(
      id: _str(json['id'], fallback: 'p${DateTime.now().millisecondsSinceEpoch}'),
      body: _str(json['body']),
      sign: _str(json['sign'], fallback: 'Bloom & Brew'),
      date: _str(json['date']),
      teaName: _str(json['teaName']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'body': body,
        'sign': sign,
        'date': date,
        'teaName': teaName,
      };
}

class DrinkRecord {
  final String id;
  final String teaName;
  final String date; // yyyy-MM-dd
  final String sugar;
  final int kcal;
  final double price;

  const DrinkRecord({
    required this.id,
    required this.teaName,
    required this.date,
    required this.sugar,
    required this.kcal,
    required this.price,
  });

  factory DrinkRecord.fromJsonSafe(Map<String, dynamic> json) {
    return DrinkRecord(
      id: _str(json['id'], fallback: '${DateTime.now().millisecondsSinceEpoch}'),
      teaName: _str(json['teaName'], fallback: '未知奶茶'),
      date: _str(json['date']),
      sugar: _str(json['sugar'], fallback: '半糖'),
      kcal: _int(json['kcal']),
      price: _double(json['price']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'teaName': teaName,
        'date': date,
        'sugar': sugar,
        'kcal': kcal,
        'price': price,
      };
}

String _str(Object? v, {String fallback = ''}) {
  if (v == null) return fallback;
  final s = v.toString();
  return s.isEmpty ? fallback : s;
}

int _int(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('$v') ?? 0;
}

double _double(Object? v) {
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse('$v') ?? 0;
}
