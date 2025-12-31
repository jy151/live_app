import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/live.dart';
import 'package:live/config/app_config.dart';
import 'package:live/utils/live_message.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/service/live_service.dart';
import 'package:video_player/video_player.dart';
import 'package:live/utils/app_util.dart' as EasyLoading;
import 'package:web_socket_channel/web_socket_channel.dart';

class LivePlayController extends GetxController {
  final state = LivePlayState();
  VideoPlayerController? videoController;

  final LiveService _listService = Get.find<LiveService>();
  final Logger _logger = Logger();

  static const _channel = EventChannel('com.wangtuo.mall/message');
  StreamSubscription? _subscription;

  final LiveWss live = LiveWss();

  final FocusNode focusNode = FocusNode();
  late final TextEditingController messageController;
  final AuthService _authService = Get.find<AuthService>();
  final UserService _userService = Get.find<UserService>();
  final LiveService _liveService = Get.find<LiveService>();

  ScrollController scrollController = ScrollController();
  @override
  void onInit() async {
    super.onInit();

    if (_authService.isLogin.value) {
      await _liveService.login(
        _userService.user.value.uid?.toString() ?? '',
        _userService.user.value.nickname ?? '暂无用户名',
      );
    }

    messageController = TextEditingController(text: state.oldMessage);
    messageController.addListener(() {
      state.oldMessage = messageController.text;
    });
    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        state.sending = true;
        update();
      } else {
        state.sending = false;
        update();
      }
    });

    state.liveId = Get.arguments['id'];
    if (state.liveId == null) {
      EasyLoading.showError('直播不存在', '请重新选择直播');
      Get.back();
      return;
    }

    ///初始化WebSocket连接
    live.init(state.liveId!);

    ///加入群组
    try {
      await LiveMessageUtil.joinGroup(groupId: state.liveId.toString());
      await getRecentMessages();

      _logger.i('加入群组成功');
    } catch (e) {
      EasyLoading.showError('加入群组失败', '请重新加入');
    }

    var liveRoomDetail = await LiveApi.getLiveRoomDetail(state.liveId!);

    state.avatar = liveRoomDetail['anchor_img'];
    state.name = liveRoomDetail['name'];
    state.m3u8 = liveRoomDetail['m3u8'];

    //监听数据
    _subscription = _channel.receiveBroadcastStream().listen((message) {
      _logger.i("接收到消息$message");
      var messageJson = jsonDecode(message);

      try {
        jsonDecode(messageJson['sender']['userExtension']);
        state.recentMessages.add(messageJson);
      } catch (e) {
        _logger.e('解析 sender 失败: $e');
        return;
      }

      update();
      //两秒后
      Future.delayed(Duration(milliseconds: 500), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    });

    await rePlay();

    update();
  }

  ///重新播放
  Future<void> rePlay() async {
    state.playingError = false;
    update();
    videoController?.dispose();
    videoController = VideoPlayerController.networkUrl(Uri.parse(state.m3u8!))
      ..addListener(() {
        final value = videoController!.value;
        if (value.hasError) {
          state.playingError = true;
          // 可以在这里做 UI 提示或重试
        }
      });
    try {
      await videoController?.initialize();
      await videoController?.play();
    } catch (e) {
      state.playingError = true;
    }

    update();
  }

  ///发送消息
  Future<void> sendMessage(String message) async {
    try {
      if (message.isEmpty) {
        return;
      }
      var res = await LiveMessageUtil.sendMessage(
        groupId: state.liveId.toString(),
        message: message,
      );
      messageController.clear();
      focusNode.unfocus();
      _logger.i('发送消息成功,$res');
    } catch (e) {
      _logger.e('发送消息失败: $e');
    }
  }

  ///获取最近消息
  Future<void> getRecentMessages() async {
    try {
      var res = await LiveMessageUtil.getRecentMessages(
        groupId: state.liveId.toString(),
      );

      state.recentMessages = jsonDecode(res);
      update();

      ///滚动到最底部
      Future.delayed(Duration(milliseconds: 10), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
      _logger.i('获取最近消息成功: $res');
    } catch (e) {
      _logger.e('获取最近消息失败: $e');
    }
  }

  @override
  void onClose() async {
    live.close();
    _subscription?.cancel();
    videoController?.dispose();
    messageController.dispose();
    focusNode.dispose();
    scrollController.dispose();
    try {
      await LiveMessageUtil.leaveGroup(groupId: state.liveId.toString());
      _logger.i('退出群组成功');
    } catch (e) {
      _logger.e('退出群组失败: $e');
    }
    super.onClose();
  }

  void showSend() {
    state.sending = true;

    update();
    focusNode.requestFocus();
  }
}

/// 直播播放页面的状态数据
class LivePlayState {
  /// 直播间ID
  int? liveId;

  /// 主播头像
  String? avatar;

  /// 主播名称
  String? name;

  /// 最近的消息列表
  var recentMessages = [];

  /// 是否正在输入消息
  var sending = false;

  /// 消息输入框内容，用于恢复输入状态
  var oldMessage = '';

  /// 播放是否出错
  var playingError = false;

  /// 播放地址
  String? m3u8;
}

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

  RxInt num_people = 0.obs;

  /// 是否手动关闭，防止自动重连
  bool _manuallyClosed = false;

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
        _logger.i('接收到消息: $message');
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
      _logger.i('发送消息成功: $message');
    } catch (e) {
      _logger.e('发送消息失败: $e');
    }
  }

  /// 消息处理
  void handleMessage(String message) {
    try {
      var messageJson = jsonDecode(message);
      var messageType = messageJson['type'];
      var data = messageJson['data'];

      if (messageType == 'ping') {
        /// 获取直播间人数
        num_people.value = data['num_people'];
      }
    } catch (e) {
      _logger.e('消息处理失败: $e');
    }
  }
}
