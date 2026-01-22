import 'dart:convert';
import 'package:logger/logger.dart';

/// 统一的 Logger 工具类
/// 配置了更长的行长度，避免长文本被截断
class AppLogger {
  static Logger? _instance;

  /// 获取配置好的 Logger 实例
  static Logger get instance { 
    _instance ??= Logger(
      printer: SimplePrinter(
        colors: true,
      ),
    );
    return _instance!;
  }

  /// 创建一个新的 Logger 实例（使用相同配置）
  /// 使用 SimplePrinter 避免文本被截断
  static Logger create() {
    return Logger(
      printer: SimplePrinter(
        colors: true,
      ),
    );
  }

  /// 创建一个使用 PrettyPrinter 的 Logger 实例（用于需要格式化输出的场景）
  static Logger createPretty() {
    return Logger(
      printer: PrettyPrinter(
        methodCount: 0, // 不显示调用栈，减少输出
        errorMethodCount: 3,
        lineLength: 2000, // 更大的行长度
        colors: true,
        printEmojis: true,
        dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
        noBoxingByDefault: true, // 不自动换行
      ),
    );
  }
}

/// Logger 扩展方法，用于分段输出超长文本
extension LoggerExtension on Logger {
  /// 分段输出长文本，避免被截断（不显示分页标记）
  void iLong(String message, {String tag = ''}) {
    const int chunkSize = 5000; // 增加每段长度，减少分段
    final prefix = tag.isNotEmpty ? '[$tag] ' : '';
    
    if (message.length <= chunkSize) {
      i('$prefix$message');
      return;
    }

    // 分段输出，但不显示分页标记
    int start = 0;
    while (start < message.length) {
      int end = (start + chunkSize < message.length) 
          ? start + chunkSize 
          : message.length;
      String chunk = message.substring(start, end);
      // 只在第一段显示 tag，后续段不显示 tag，让输出看起来连续
      if (start == 0) {
        i('$prefix$chunk');
      } else {
        i(chunk);
      }
      start = end;
    }
  }

  /// 分段输出长文本（错误级别，不显示分页标记）
  void eLong(String message, {String tag = ''}) {
    const int chunkSize = 5000; // 增加每段长度，减少分段
    final prefix = tag.isNotEmpty ? '[$tag] ' : '';
    
    if (message.length <= chunkSize) {
      e('$prefix$message');
      return;
    }

    int start = 0;
    while (start < message.length) {
      int end = (start + chunkSize < message.length) 
          ? start + chunkSize 
          : message.length;
      String chunk = message.substring(start, end);
      // 只在第一段显示 tag，后续段不显示 tag，让输出看起来连续
      if (start == 0) {
        e('$prefix$chunk');
      } else {
        e(chunk);
      }
      start = end;
    }
  }

  /// 格式化输出 JSON 数据（自动分段）
  void iJson(dynamic data, {String tag = ''}) {
    try {
      String jsonString;
      if (data is String) {
        jsonString = data;
      } else {
        const encoder = JsonEncoder.withIndent('  ');
        jsonString = encoder.convert(data);
      }
      iLong(jsonString, tag: tag.isEmpty ? 'JSON' : tag);
    } catch (error) {
      i('$tag JSON 格式化失败: $error\n原始数据: $data');
    }
  }

  /// 格式化输出 JSON 数据（错误级别，自动分段）
  void eJson(dynamic data, {String tag = ''}) {
    try {
      String jsonString;
      if (data is String) {
        jsonString = data;
      } else {
        const encoder = JsonEncoder.withIndent('  ');
        jsonString = encoder.convert(data);
      }
      eLong(jsonString, tag: tag.isEmpty ? 'JSON' : tag);
    } catch (error) {
      e('$tag JSON 格式化失败: $error\n原始数据: $data');
    }
  }
}

