import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/config/app_config.dart';
import 'package:live/utils/logger_util.dart';
import 'package:live/service/auth_service.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// WebSocket管理类（用于聊天通讯）
class MessageWss {
  /// 日志
  final Logger _logger = AppLogger.create();

  /// WebSocket 通道对象
  WebSocketChannel? _channel;

  /// 流订阅
  StreamSubscription? _subscription;

  /// 发送 ping 的定时器（可选，根据需求启用）
  Timer? _pingTimer;

  /// 重连的定时器
  Timer? _reconnectTimer;

  /// 已重连次数
  int _reconnectAttempts = 0;

  /// 是否手动关闭，防止自动重连
  bool _manuallyClosed = false;

  /// 连接参数
  String _type = "user";
  int? _formType;

  /// 消息回调
  Function(String message)? _onMessage;
  Function()? _onOpen;
  Function()? _onClose;
  Function(dynamic error)? _onError;

  final AuthService _authService = Get.find<AuthService>();

  static final String _baseUrl = AppConfig.appWs; 


  var timer;
  MessageWss();

  /// 初始化WebSocket连接
  void connect({
    String type = "user",
    required int form_type,
    Function()? onOpen,
    Function(String message)? onMessage,
    Function()? onClose,
    Function(dynamic error)? onError,
  }) {
    _type = type;
    _formType = form_type;
    _onOpen = onOpen;
    _onMessage = onMessage;
    _onClose = onClose;
    _onError = onError;
    _manuallyClosed = false;
    _connect();
  }

  /// 建立WebSocket连接
  void _connect() {
    try {
      // 如果已有连接，先断开
      _subscription?.cancel();
      _pingTimer?.cancel();
      
      String token = _authService.getToken() ?? '';
      final wsUrl = "$_baseUrl?type=$_type&token=$token&form_type=$_formType";
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _logger.i('WebSocket连接已建立: $wsUrl');

      timer = Timer.periodic(Duration(seconds: 10), (timer) {
        sendMessage('{"type":"ping"}');
      });
      
      // 触发 onOpen 回调
      _onOpen?.call();
    } catch (e) {
      _logger.e('初始化WebSocket失败: $e');
      _onError?.call(e);
      _scheduleReconnect();
      return;
    }


    // 监听WebSocket消息流
    _subscription = _channel!.stream.listen(
      (message) {
        if (message is String) {
          _handleMessage(message);
        }
      },
      onDone: () {
        _logger.i('WebSocket断开连接');
        _onClose?.call();
        if (!_manuallyClosed) {
          _scheduleReconnect();
        }
      },
      onError: (error) {
        _logger.e('WebSocket错误: $error');
        _onError?.call(error);
        if (!_manuallyClosed) {
          _scheduleReconnect();
        }
      },
      cancelOnError: true,
    );
  }

  /// 安排重连WebSocket
  void _scheduleReconnect() {
    if (_reconnectTimer != null && _reconnectTimer!.isActive) {
      // 已经在尝试重连，不要再加
      return;
    }
    _reconnectAttempts += 1;
    int delaySeconds =
        2 * (_reconnectAttempts > 10 ? 10 : _reconnectAttempts); // 最长20秒
    _logger.i('将在$delaySeconds秒后尝试重连...');
    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      _logger.i('正在尝试第$_reconnectAttempts次重连...');
      _connect();
    });
  }

  /// 手动关闭WebSocket及其所有计时器
  void disconnect() {
    _manuallyClosed = true;
    try {
      timer?.cancel();
      timer = null;
      _subscription?.cancel();
      _subscription = null;
      _pingTimer?.cancel();
      _pingTimer = null;
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _reconnectAttempts = 0;
      _channel?.sink.close();
      _channel = null;
      _logger.i('WebSocket已手动关闭');
    } catch (e) {
      _logger.e('关闭WebSocket失败: $e');
    }
  }

  /// 发送消息
  void sendMessage(String message) {
    try {
      _channel?.sink.add(message);
      _logger.i('发送消息成功: $message');
    } catch (e) {
      _logger.e('发送消息失败: $e');
    }
  }

  /// 发送JSON消息
  void sendJsonMessage(Map<String, dynamic> message) {
    try {
      sendMessage(jsonEncode(message));
    } catch (e) {
      _logger.e('发送JSON消息失败: $e');
    }
  }

  /// 消息处理
  void _handleMessage(String message) {
    try {
      _logger.i('消息处理: $message');
      _onMessage?.call(message);

    } catch (e) {
      _logger.e('消息处理失败: $e');
    }
  }

  /// 检查连接状态
  bool get isConnected => _channel != null;
}