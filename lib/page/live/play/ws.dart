import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/config/app_config.dart';
import 'package:live/service/auth_service.dart';
import 'package:web_socket_channel/web_socket_channel.dart';


/// WebSocket管理类（用于直播通讯与保活）
class LiveWss {
  /// 日志
  final Logger _logger = Logger();

  /// WebSocket 通道对象
  WebSocketChannel? channel;

  /// 发送 ping 的定时器
  Timer? timer;

  /// 重连的定时器
  Timer? reconnectTimer;

  /// 已重连次数
  int _reconnectAttempts = 0;

  /// 当前直播间ID
  int? _liveId;

  /// 是否手动关闭，防止自动重连
  bool _manuallyClosed = false;

 Function(String, dynamic)? messageCallback;


  
 LiveWss({required this.messageCallback}){
  messageCallback = messageCallback;
 }
  /// 初始化WebSocket连接
  void init(int liveId) {
    _liveId = liveId;
    _manuallyClosed = false;
    _connect();
  }

  /// 建立WebSocket连接
  void _connect() {
    try {
      // 获取token并拼接连接地址
      final authService = Get.find<AuthService>();
      var token = authService.getToken();

      final wsUrl = Uri.parse(
        '${AppConfig.appWs}/new_lucky_bag?token=$token&formType=2&type=user&liveId=$_liveId',
      );
      channel = WebSocketChannel.connect(wsUrl);

      _logger.i('WebSocket连接已建立: $wsUrl');
    } catch (e) {
      _logger.e('初始化WebSocket失败: $e');
      _scheduleReconnect();
      return;
    }

    // 启动心跳，每秒1次
    timer?.cancel();
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      try {
        sendMessage({"type": "ping", "liveId": _liveId});
      } catch (e) {
        _logger.e('发送ping失败: $e');
      }
    });

    // 监听WebSocket消息流
    channel!.stream.listen(
      (message) {
        // _logger.i('接收到消息: $message');
        // 可以在这里处理心跳超时重置等逻辑
        handleMessage(message);
      },
      onDone: () {
        _logger.i('WebSocket断开连接');
        if (!_manuallyClosed) {
          _scheduleReconnect();
        }
      },
      onError: (error) {
        _logger.e('WebSocket错误: $error');
        if (!_manuallyClosed) {
          _scheduleReconnect();
        }
      },
      cancelOnError: true,
    );
  }

  /// 安排重连WebSocket
  void _scheduleReconnect() {
    if (reconnectTimer != null && reconnectTimer!.isActive) {
      // 已经在尝试重连，不要再加
      return;
    }
    _reconnectAttempts += 1;
    int delaySeconds =
        2 * (_reconnectAttempts > 10 ? 10 : _reconnectAttempts); // 最长20秒
    _logger.i('将在$delaySeconds秒后尝试重连...');
    reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      _logger.i('正在尝试第$_reconnectAttempts次重连...');
      _connect();
    });
  }

  /// 手动关闭WebSocket及其所有计时器
  void close() async {
    _manuallyClosed = true;
    try {
      await channel?.sink.close();
      timer?.cancel();
      reconnectTimer?.cancel();
      _reconnectAttempts = 0;

      channel = null; 
      _logger.i('WebSocket已手动关闭');
    } catch (e) {
      _logger.e('关闭WebSocket失败: $e');
    }
  }

  void sendMessage(Map message) {
    try {
      channel?.sink.add(jsonEncode(message));
      // _logger.i('发送消息成功: ${jsonEncode(message)}');
    } catch (e) {
      _logger.e('发送消息失败: $e');
    }
  }

  /// 消息处理
  void handleMessage(String message) async {
    try {
      var messageJson = jsonDecode(message);
      var messageType = messageJson['type'];
      var data = messageJson['data'];

      messageCallback?.call(messageType, data);
      
    } catch (e) {
      _logger.e('消息处理失败: $e');
    }
  }
}
