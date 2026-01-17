import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/wigets/view.dart';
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
import 'package:live/page/live/play/micro/view.dart';
import 'package:live/page/live/play/goods/view.dart';
import 'package:live/page/live/play/lucky_bag/view.dart';
import 'package:live/page/live/play/cart/controller.dart';
import 'package:live/page/live/play/gift/controller.dart';
import 'package:live/page/live/play/micro/controller.dart';
import 'package:live/page/live/play/goods/controller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/live/play/lucky_bag/controller.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class LivePlayController extends GetxController {
  final state = LivePlayState();
  VideoPlayerController? videoController;

  final Logger _logger = Logger();
  static const _channel = EventChannel('com.wangtuo.mall/message');
  StreamSubscription? _subscription;
  final LiveWss live = LiveWss();

  late FocusNode focusNode;
  late TextEditingController messageController;
  final AuthService _authService = Get.find<AuthService>();
  final UserService _userService = Get.find<UserService>();
  final LiveService _liveService = Get.find<LiveService>();

  late ScrollController scrollController;

  InAppWebViewController? webViewController;

  /// 是否是主播
  bool get isAnchor =>
      _userService.user.value.uid?.toString() == state.anchor_id.toString();

  void initWebViewController(InAppWebViewController? controller) async {
    // 清空连麦用户列表
    state.linkMicWaitingList.clear();
    state.linkMicUserList.clear();
    state.isApplyingLinkMic = false;
    await refreshLinkMicList();
    webViewController = controller;

    /// 加入频道
    joinChannel(
      state.liveId.toString(),
      _userService.user.value.uid!.toString(),
      'communication',
      Get.arguments['watchType'] ?? 0,
    ); 
  }

  /// 加入频道
  Future<void> joinChannel(
    String channelId,
    String userId,
    String channelProfile,
    int watchType,
  ) async {
    if (watchType == 0) {
      await callWebViewMethod('joinChannel', {
        'channelId': state.liveId.toString(),
        'userId': _userService.user.value.uid!.toString(),
        'channelProfile': 'interactive_live',
        'anchorId': state.anchor_id.toString(),
        'userName': _userService.user.value.nickname ?? '',
        'avatar': _userService.user.value.avatar ?? '',
      });
    } else {
      await callWebViewMethod('joinChannel', {
        'channelId': state.liveId.toString(),
        'userId': _userService.user.value.uid!.toString(),
        'channelProfile': 'communication',
        'anchorId': state.anchor_id.toString(),
        'userName': _userService.user.value.nickname ?? '',
        'avatar': _userService.user.value.avatar ?? '',
      });
    }
  }

  ///调用wevview 方法
  Future<void> callWebViewMethod(String method, Map? params) async {
    await webViewController?.evaluateJavascript(
      source: 'window.$method(${jsonEncode(params)})',
    );
  }

  @override
  void onInit() async {
    focusNode = FocusNode();
    messageController = TextEditingController();
    scrollController = ScrollController();

    if (_authService.isLogin.value) {
      await _liveService.login(
        _userService.user.value.uid?.toString() ?? '',
        _userService.user.value.nickname ?? '暂无用户名',
        _userService.user.value.avatar ?? '',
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
    await checkPermission();
    await getLiveToken();

    ///初始化WebSocket连接
    live.init(state.liveId!);

    // await rePlay();

    /// 获取直播间礼物列表
    state.giftList = await LiveApi.getLiveGiftList() ?? [];

    update();
    super.onInit();
  }

  Future<void> checkPermission() async {
    /// 只有安卓需要检查权限
    if (!GetPlatform.isAndroid) {
      return;
    }
    // 检查相机权限
    var cameraStatus = await Permission.camera.status;
    if (!cameraStatus.isGranted) {
      if (cameraStatus.isPermanentlyDenied) {
        EasyLoading.showError('请在设置中授予相机权限');
        await openAppSettings();
        Get.back();
        return;
      }
      var cameraPermission = await Permission.camera.request();
      if (!cameraPermission.isGranted) {
        EasyLoading.showError('请授予相机权限');
        Get.back();
        return;
      }
    }

    // 检查麦克风权限
    var microphoneStatus = await Permission.microphone.status;
    if (!microphoneStatus.isGranted) {
      if (microphoneStatus.isPermanentlyDenied) {
        EasyLoading.showError('请在设置中授予麦克风权限');
        await openAppSettings();
        Get.back();
        return;
      }
      var microphonePermission = await Permission.microphone.request();
      if (!microphonePermission.isGranted) {
        EasyLoading.showError('请授予麦克风权限');
        Get.back();
        return;
      }
    }
  }

  Future<void> getLiveToken() async {
    var token = await LiveApi.getLiveToken(_userService.user.value.uid!);
    //将 json 装换成 url参数
    token['userId'] = _userService.user.value.uid!;
    var url = Uri.encodeComponent(json.encode(token));
    state.liveParams = url;
    update(['live_player_back']);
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
    state.anchor_id = liveRoomDetail['uid'];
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
    _subscription = _channel.receiveBroadcastStream().listen((message) async {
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

        ///上连麦申请
        if (messageJson['type'] == 998) {
          if (isAnchor) {
            var userExtension = jsonDecode(
              messageJson['sender']['userExtension'],
            );
            userExtension['createTime'] = DateTime.now().millisecondsSinceEpoch;
            userExtension['messageId'] = messageJson['messageId'];
            state.linkMicWaitingList[userExtension['userId']] = userExtension;
            _logger.i('收到上连麦申请: $userExtension');
            refreshLinkMicList();
          }
        }

        ///同意上麦
        if (messageJson['type'] == 997) {
          var userId = messageJson['data'];
          if (_userService.user.value.uid?.toString() == userId) {
            EasyLoading.show();
            try {
              await callWebViewMethod('joinChannel', {
                'channelId': state.liveId.toString(),
                'userId': _userService.user.value.uid!.toString(),
                'channelProfile': 'communication',
                'anchorId': state.anchor_id.toString(),
                'userName': _userService.user.value.nickname ?? '',
                'avatar': _userService.user.value.avatar ?? '',
              });
            } catch (e) {
              Get.showSnackbar(GetSnackBar(message: '连麦失败'));
            } finally {
              EasyLoading.dismiss();
            }
          }
        }

        /// 踢出排队 或者主动退出连麦
        if (messageJson['type'] == 996) {
          if (isAnchor) {
            //用户主动退出连麦
            state.linkMicWaitingList.remove(messageJson['data']);
            refreshLinkMicList();
          }

          /// 如果当前用户不是主播并且在连麦模式的话那么则退出连麦
          var userId = messageJson['data'];
          if (_userService.user.value.uid?.toString() == userId) {
     
              await callWebViewMethod('joinChannel', {
                'channelId': state.liveId.toString(),
                'userId': _userService.user.value.uid!.toString(),
                'channelProfile': 'interactive_live',
                'anchorId': state.anchor_id.toString(),
                'userName': _userService.user.value.nickname ?? '',
                'avatar': _userService.user.value.avatar ?? '',
              });
              state.isApplyingLinkMic = false;
              Get.snackbar("提示", "你被主播请下麦了",backgroundColor: Colors.white);
              update();
           
          }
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

  /// 退出直播间（带确认对话框）
  Future<void> exitLive() async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text('确认退出'),
        content: Text('确定要退出直播间吗？'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              await callWebViewMethod('leaveChannel', null);
              Get.back(result: true);
            },
            child: Text('退出'),
          ),
        ],
      ),
    );
    if (result == true) {
      Get.back();
    }
  }

  /// 开播 下播
  void changeDowncast(var args) {
    update(['live_player_stop']);
  }

  void addRemoteUser(var args) {
    state.remoteUserList.add(args[0]);
    update(['live_player_num']);
  }

  void removeRemoteUser(var args) async {
    state.remoteUserList.remove(args[0]);
    state.linkMicWaitingList.remove(args[0]);
    state.linkMicUserList.remove(args[0]);
    
    await refreshLinkMicList();
    update(['live_player_num']);
  }

  void addLinkMic() {
    LiveMessageUtil.sendMessage(
      groupId: state.liveId.toString(),
      message: "1",
      type: 998,
    );
    update(['live_player_link_mic']);
  }

  void addLinkMicUser(List<dynamic> args) async {
    try{
      var userInfos = await LiveApi.getUserInfos(args);
      await callWebViewMethod('setUserInfos', {"list":userInfos});
    }catch(e){
      _logger.e('添加连麦用户失败: $e');
    }
    state.linkMicUserList.add(args[0]);
    if (isAnchor) {
      await refreshLinkMicList();
    }
    update(['live_player_link_mic', 'live_player_stop','link_mic_apply']);
  }

  void removeLinkMicUser(List<dynamic> args) async {
    state.linkMicUserList.remove(args[0]);
    if (isAnchor) {
      await refreshLinkMicList();
    }
    update(['live_player_link_mic', 'live_player_stop','link_mic_apply']);
  }

  void showLinkMic() {
    ///如果是主播则打开的是连麦申请列表，用户则发送连麦申请
    if (isAnchor) {
      showAppBottomSheet(
        Get.context!,
        LivePlayMicroView(),
        initController: () async {
          await refreshLinkMicList();
        },
      );
    } else {
      if (!state.isApplyingLinkMic) {
        LiveMessageUtil.sendMessage(
          groupId: state.liveId.toString(),
          message: "1",
          type: 998,
        );
        state.isApplyingLinkMic = true;
      } else {
        /// 取消连麦申请
        showConfirmDialog(
          context: Get.context!,
          title: '取消连麦申请',
          content: '确定要取消连麦申请吗？',
          onConfirm: () {
            LiveMessageUtil.sendMessage(
              groupId: state.liveId.toString(),
              message: _userService.user.value.uid!.toString(),
              type: 996,
            );
            state.isApplyingLinkMic = false;
          },
        );
      }
    }
  }

  /// 刷新连麦列表
  refreshLinkMicList() async {
    await Get.find<LivePlayMicroController>().init(
      state.linkMicWaitingList,
      state.linkMicUserList,
      state.liveId!,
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

  var liveParams = '';

  ///   0 主播 1.观众
  var watchType = 0;

  /// 在线用户 id 列表 Set
  var remoteUserList = Set();

  /// 连麦列表等待处理
  var linkMicWaitingList = {};

  /// 麦上用户 id 列表 Set
  var linkMicUserList = Set();

  /// 是否在申请连麦
  var isApplyingLinkMic = false;

  /// 主播是否正常推流
  var isHealthy = true;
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
    } catch (e) {
      _logger.e('消息处理失败: $e');
    }
  }
}
