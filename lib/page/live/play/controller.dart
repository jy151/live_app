import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/live.dart';
import 'package:live/config/app_config.dart';
import 'package:live/utils/live_message.dart';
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

  final LiveWss _liveWss = LiveWss();

  final FocusNode focusNode = FocusNode();
  late final TextEditingController messageController;

  ScrollController scrollController = ScrollController();
  @override
  void onInit() async {
    super.onInit();

    _liveWss.init();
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

  ///重新播放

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

class LivePlayState {
  int? liveId;
  String? avatar;
  String? name;
  var recentMessages = [];

  var sending = false;

  var oldMessage = '';

  var playingError = false;

  String? m3u8;
}

class LiveWss {
  final Logger _logger = Logger();
  WebSocketChannel? channel;
  var timer;
  void init() {
    try {
      final authService = Get.find<AuthService>();
      var token = authService.getToken();

      final wsUrl = Uri.parse(
        '${AppConfig.appWs}/new_lucky_bag?token=$token&formType=2&type=user',
      );
      channel = WebSocketChannel.connect(wsUrl);
    } catch (e) {
      _logger.e('初始化WebSocket失败: $e');
    }
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      channel?.sink.add(jsonEncode({"type": "ping"}));
    });

    channel!.stream.listen(
      (message) {
        _logger.i('接收到消息: $message');
      },
      onError: (error) {
        _logger.e('WebSocket错误: $error');
      },
    );
  }

  void close() {
    channel?.sink.close();
    timer?.cancel();
  }
}
