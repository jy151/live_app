import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/config/app_config.dart';
import 'package:live/utils/live_message.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/service/live_service.dart';
import 'package:video_player/video_player.dart';
import 'package:live/page/live/play/cart/view.dart';
import 'package:live/page/live/play/gift/view.dart';
import 'package:live/page/live/play/goods/view.dart';
import 'package:live/page/live/play/lucky_bag/view.dart';
import 'package:live/page/live/play/cart/controller.dart';
import 'package:live/page/live/play/gift/controller.dart';
import 'package:live/page/live/play/goods/controller.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/live/play/lucky_bag/controller.dart';

class LivePlayController extends GetxController {
  final state = LivePlayState();
  VideoPlayerController? videoController;

  final Logger _logger = Logger();
  static const _channel = EventChannel('com.wangtuo.mall/message');
  StreamSubscription? _subscription;
  final LiveWss live = LiveWss();

  final FocusNode focusNode = FocusNode();
  final TextEditingController messageController = TextEditingController();
  final AuthService _authService = Get.find<AuthService>();
  final UserService _userService = Get.find<UserService>();
  final LiveService _liveService = Get.find<LiveService>();

  ScrollController scrollController = ScrollController();

  @override
  void onInit() async {
    if (_authService.isLogin.value) {
      await _liveService.login(
        _userService.user.value.uid?.toString() ?? '',
        _userService.user.value.nickname ?? '暂无用户名',
      );
    }

    ///礼物播放定时器
    state.giftTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (state.playingGiftList.isNotEmpty && !state.isPlayingGift) {
        //取第一条进行播放
        var gift = state.playingGiftList.first;
        state.currentGiftUrl = gift['file'];
        state.isPlayingGift = true;
        _logger.i("准备播放礼物动画，URL: ${state.currentGiftUrl}");
        update(['gift_animation']);
      }
    });
    await joinMessageGroup();
    await getRecentMessages();
    await getRoomDetail();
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

    ///初始化WebSocket连接
    live.init(state.liveId!);

    await rePlay();

    /// 获取直播间礼物列表
    state.giftList = await LiveApi.getLiveGiftList() ?? [];

    update();
    super.onInit();
  }

  /// 加入消息组
  Future<void> joinMessageGroup() async {
    try {
      /// 加载直播间基础消息
      state.liveId = Get.arguments['id'];
      if (state.liveId == null) {
        EasyLoading.showError('直播不存在');
        Get.back();
        return;
      }
      await LiveMessageUtil.joinGroup(groupId: state.liveId.toString());
      _logger.i('加入群组成功');
    } catch (e) {
      EasyLoading.showError('加入群组失败');
      throw Exception(e);
    }
  }

  /// 获取直播间详情消息
  Future<void> getRoomDetail() async {
    ///直播间基本消息
    var liveRoomDetail = await LiveApi.getLiveRoomDetail(state.liveId!);

    state.avatar = liveRoomDetail['anchor_img'];
    state.name = liveRoomDetail['name'];
    state.m3u8 = liveRoomDetail['m3u8'];
    state.anchor_id = liveRoomDetail['anchor_id'];
    state.isLike = liveRoomDetail['is_like'];

    update();
  }

  ///重新播放
  Future<void> rePlay() async {
    state.playingError = false;
    update();
    videoController?.dispose();
    videoController =
        VideoPlayerController.networkUrl(Uri.parse(state.m3u8 ?? ''))
          ..addListener(() {
            final value = videoController!.value;
            if (value.hasError) {
              state.playingError = true;
              // 可以在这里做 UI 提示或重试
              update();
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

    /// 监听消息
    _subscription = _channel.receiveBroadcastStream().listen((message) {
      var messageJson = jsonDecode(message);
      try {
        jsonDecode(messageJson['sender']['userExtension']);

        ///礼物消息
        if (messageJson['type'] == 999) {
          //获取礼物
          var giftData = jsonDecode(messageJson['data']);
          _logger.i("收到礼物消息: $giftData");
          state.playingGiftList.add(giftData);
        }
        state.recentMessages.add(messageJson);
        update();
      } catch (e) {
        _logger.e('解析 sender 失败: $e');
        return;
      }

      //两秒后
      Future.delayed(Duration(milliseconds: 500), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    });
  }

  void showSend() {
    state.sending = true;
    update();
    focusNode.requestFocus();
  }

  /// 礼物动画播放完成
  void giftComlete() {
    //删除第一条礼物
    if (state.playingGiftList.isNotEmpty) {
      state.playingGiftList.removeAt(0);
      state.isPlayingGift = false;
      update(['gift_animation']);
    }
  }

  ///关注直播间
  void followLive() async {
    try {
      EasyLoading.show();
      var isLike = state.isLike == 1 ? 0 : 1;
      await LiveApi.followTheAnchor(id: state.liveId!, status: isLike);
      await getRoomDetail();
      EasyLoading.dismiss();
    } catch (e) {
      _logger.e('关注直播间失败: $e');
      showError(e, "关注直播间失败");
    }
  }

  ///显示礼物
  void showGift() async {
    var data = await showAppBottomSheet(
      Get.context!,
      LivePlayGiftView(),
      initController: () async {
        await Get.find<LivePlayGiftController>().init();
      },
    );
    if (data != null) {
      try {
        await LiveMessageUtil.sendMessage(
          groupId: state.liveId.toString(),
          message: jsonEncode(data),
          type: 999,
        );
      } catch (e) {
        _logger.e('发送礼物失败: $e');
      }
    }
  }

  @override
  void onClose() async {
    live.close();
    state.giftTimer?.cancel();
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

  void showGoods() async {
    await showAppBottomSheet(
      Get.context!,
      LivePlayGoodsView(),
      initController: () async {
        await Get.find<LivePlayGoodsController>().init(
          state.topGoodsId,
          state.liveId!,
        );
      },
    );
  }

  void showLuckyBag() async {
    await showAppBottomSheet(
      Get.context!,
      LuckyBagView(),
      initController: () async {
        await Get.find<LuckyBagController>().init();
      },
    );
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

  //是否在播放礼物动画
  var isPlayingGift = false;

  ///礼物列表
  var giftList = [];

  var playingGiftList = [];

  /// 当前播放的礼物URL
  String? currentGiftUrl;

  ///礼物播放
  Timer? giftTimer;

  var anchor_id = 0;

  var isLike = 0;

  var topGoodsId = -1;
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
      // _logger.i('发送消息成功: $message');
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
