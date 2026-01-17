import 'package:flutter/services.dart';

class LiveMessageUtil {
  static const MethodChannel _channel = MethodChannel(
    'com.wangtuo.mall/liveMessage',
  );

  ///初始化 SDK
  static Future initSdk({
    required String appId,
    required String appSign,
  }) async {
    return _channel.invokeMethod('initSDK', {
      'appId': appId,
      'appSign': appSign,
    });
  }

  ///登录
  static Future login({
    required String userId,
    required String username,
    required String appId,
    required String appKey,
    required String avatar,
    String role = 'user',
  }) async {
    return _channel.invokeMethod('login', {
      'userId': userId,
      'username': username,
      'appId': appId,
      'appKey': appKey,
      'avatar': avatar,
      'role': role,
    });
  }

  ///是否完成初始化
  static Future isInited() async {
    return _channel.invokeMethod('isInited');
  }

  ///是否登录
  static Future isLogin() async {
    return _channel.invokeMethod('isLogin');
  }

  /// 获取最近消息
  static Future getRecentMessages({required String groupId}) async {
    return _channel.invokeMethod('getRecentMessage', {'groupId': groupId});
  }

  /// 加入群组
  static Future joinGroup({required String groupId}) async {
    return _channel.invokeMethod('joinGroup', {'groupId': groupId});
  }

  /// 退出群组
  static Future leaveGroup({required String groupId}) async {
    return _channel.invokeMethod('leaveGroup', {'groupId': groupId});
  }

  /// 发送消息 888是普通消息
  /// 999是礼物消息
  static Future sendMessage({
    required String groupId,
    required String message,
    int? type = 888,
  }) async {
    return _channel.invokeMethod('sendMessage', {
      'groupId': groupId,
      'message': message,
      'type': type,
    });
  }
}
