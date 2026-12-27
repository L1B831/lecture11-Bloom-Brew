import 'dart:async';

import 'models.dart';
import 'seed.dart';

/// 网络错误三分类，对应真实项目里的 connectionError / timeout / badResponse。
enum NetErrorType { offline, timeout, business }

class NetError implements Exception {
  final NetErrorType type;
  final String message;
  NetError(this.type, this.message);

  @override
  String toString() => message;
}

/// 网络场景开关，供演示面板切换。
enum NetworkMode { normal, offline, timeout, business }

/// 模拟接口层：用 Future.delayed 复现真实请求的延迟与失败。
/// 知识点：第 11 章 http 请求与错误分类。
class MockApi {
  static NetworkMode mode = NetworkMode.normal;

  static Future<T> request<T>(
    T Function() build, {
    Duration delay = const Duration(milliseconds: 900),
  }) async {
    final wait =
        mode == NetworkMode.timeout ? const Duration(seconds: 4) : delay;
    await Future.delayed(wait);

    switch (mode) {
      case NetworkMode.offline:
        throw NetError(NetErrorType.offline, '网络好像断了，检查一下连接');
      case NetworkMode.timeout:
        throw NetError(NetErrorType.timeout, '请求超时，稍后再试试');
      case NetworkMode.business:
        throw NetError(NetErrorType.business, '服务开小差了，请稍后重试');
      case NetworkMode.normal:
        return build();
    }
  }

  /// 按心情取推荐，模拟服务端返回 JSON 数组。
  static Future<List<MilkTea>> fetchRecommend(String mood) {
    return request(() {
      final list = seedTea.where((t) => t.mood == mood).toList();
      return list.isEmpty ? seedTea.take(3).toList() : list;
    });
  }

  static Future<List<MilkTea>> fetchAll() {
    return request(() => List<MilkTea>.from(seedTea));
  }

  /// 收藏列表接口。
  static Future<List<MilkTea>> fetchByIds(List<String> ids) {
    return request(
      () => seedTea.where((t) => ids.contains(t.id)).toList(),
      delay: const Duration(milliseconds: 600),
    );
  }
}
