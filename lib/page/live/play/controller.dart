import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/wigets/view.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/page/live/play/ws.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/utils/live_message.dart';
import 'package:live/page/live/play/state.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/service/live_service.dart';
import 'package:live/page/live/play/gift/view.dart';
import 'package:live/page/live/play/micro/view.dart';
import 'package:live/page/live/play/goods/view.dart';
import 'package:live/page/live/play/lucky_bag/view.dart';
import 'package:live/page/live/play/gift/controller.dart';
import 'package:live/page/live/play/micro/controller.dart';
import 'package:live/page/live/play/goods/controller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/live/play/lucky_bag/controller.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class LivePlayController extends GetxController {
  final state = LivePlayState();

  final Logger _logger = Logger();
  static const _channel = EventChannel('com.wangtuo.mall/message');
  StreamSubscription? _subscription;
  LiveWss get live => LiveWss(
    messageCallback: (messageType, data) => messageCallback(messageType, data),
  );

  late FocusNode focusNode;
  late TextEditingController messageController;
  final AuthService _authService = Get.find<AuthService>();
  final UserService _userService = Get.find<UserService>();
  final LiveService _liveService = Get.find<LiveService>();

  ScrollController scrollController = ScrollController();

  InAppWebViewController? webViewController;

  Timer? luckyBagTimer;

  /// 是否是主播
  bool get isAnchor =>
      _userService.user.value.uid?.toString() == state.anchor_id.toString();

  void messageCallback(String messageType, dynamic data) async {
    /// 置顶商品
    if (messageType == 'hotGoods') {
      var goods = await GoodsApi.getGoodsDetail(data['id']);
      state.hotGoods = goods;
      state.topGoodsId = data['id'];
      update(['live_player_hot_goods']);
    } 

    ///福袋
    if (messageType == 'new_lucky_bag') {
      state.luckyBag[data['id']] = data;
      update(['live_player_lucky_bag']);
    }
    if (messageType == 'new_red_envelope') {
      state.redBag[data['id']] = data;
      update(['live_player_lucky_bag']);
    }
  }

  void initWebViewController(InAppWebViewController? controller) async {
    state.liveId = Get.arguments['id'] ?? 0;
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
    if (webViewController == null) {
      _logger.w('WebViewController is null, cannot call $method');
      return;
    }

    try {
      await webViewController?.evaluateJavascript(
        source: 'window.$method(${jsonEncode(params)})',
      );
    } catch (e) {
      _logger.e('Error calling WebView method $method: $e');
      // 如果 WebViewController 已被 dispose，忽略错误
      if (e.toString().contains('disposed')) {
        _logger.w('WebViewController was disposed, ignoring error');
        return;
      }
      rethrow;
    }
  }

  @override
  void onInit() async {
    state.watchType = Get.arguments['watchType'] ?? 0;
    state.camera = int.parse(Get.arguments['camera'] ?? "0");
    state.liveId = Get.arguments['id'] ?? 0;
    focusNode = FocusNode();
    messageController = TextEditingController();
    if (_authService.isLogin.value) {
      await _liveService.login(
        _userService.user.value.uid?.toString() ?? '',
        _userService.user.value.nickname ?? '暂无用户名',
        _userService.user.value.avatar ?? '',
      );
    }

    ///删除过期福袋
    luckyBagTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (state.luckyBag.isNotEmpty) {
        for (var item in state.luckyBag.values) {
          var now = DateTime.now().millisecondsSinceEpoch;
          if ((item['end_lucky_bag_time'] ?? 0) * 1000 < now) {
            state.luckyBag.remove(item['id']);
            update(['live_player_lucky_bag']);
          }
        }
        if (state.redBag.isNotEmpty) {
          for (var item in state.redBag.values) {
            var now = DateTime.now().millisecondsSinceEpoch;
            if ((item['end_time'] ?? 0) * 1000 < now) {
              state.redBag.remove(item['id']);
              update(['live_player_lucky_bag']);
            }
          }
        }
      }
    });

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

    ///初始化WebSocket连接
    live.init(state.liveId!);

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

  /// 加入消息组
  Future<void> joinMessageGroup() async {
    try {
      /// 加载直播间基础消息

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
    update(['live_player_status', 'live_player_back']);
  }

  ///发送消息
  Future<void> sendMessage(String message) async {
    try {
      /// 如果消息是福袋则添加到已完成消息任务的福袋中

      state.messageTaskLuckyBagIds.addAll(state.luckyBag.keys);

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
            Get.snackbar("提示", "ni'duan", backgroundColor: Colors.white);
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
      // await getRoomDetail();
      state.isLike = isLike;
      update();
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

    // 尝试离开频道（如果 WebViewController 还可用）
    try {
      if (webViewController != null) {
        await callWebViewMethod('leaveChannel', null);
      }
    } catch (e) {
      _logger.e('Error leaving channel in onClose: $e');
      // 忽略错误，继续清理
    }

    messageController.dispose();
    focusNode.dispose();
    scrollController.dispose();

    luckyBagTimer?.cancel();

    try {
      await LiveMessageUtil.leaveGroup(groupId: state.liveId.toString());
      _logger.i('退出群组成功');
    } catch (e) {
      _logger.e('退出群组失败: $e');
    }

    // 清理 WebViewController 引用
    webViewController = null;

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

  void showLuckyBag(id) async {
    await showAppBottomSheet(
      Get.context!,
      LuckyBagView(),
      initController: () async {
        await Get.find<LuckyBagController>().init(
          id,
          state.messageTaskLuckyBagIds.contains(id),
          //关注
          state.isLike,
        );
      },
    );
  }

  /// 退出直播间（带确认对话框）
  Future<void> exitLive() async {
    var result = await showConfirmDialog(
      context: Get.context!,
      title: '确认退出',
      content: '确定要退出直播间吗？',
      onConfirm: () async {
        // 先调用 leaveChannel，然后再关闭页面
        try {
          await callWebViewMethod('leaveChannel', null);
        } catch (e) {
          _logger.e('Error calling leaveChannel: $e');
          // 即使失败也继续关闭页面
        }
        // 延迟一下确保 leaveChannel 调用完成
        await Future.delayed(Duration(milliseconds: 100));
        Get.back(result: true);
      },
    );
    if (result == true) {
      Get.back();
    }
  }

  /// 开播 下播
  void changeDowncast(var args) {
    update(['live_player_status']);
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
    try {
      var userInfos = await LiveApi.getUserInfos(args);
      await callWebViewMethod('setUserInfos', {"list": userInfos});
    } catch (e) {
      _logger.e('添加连麦用户失败: $e');
    }
    state.linkMicUserList.add(args[0]);
    if (isAnchor) {
      await refreshLinkMicList();
    }
    update(['live_player_link_mic', 'live_player_status', 'link_mic_apply']);
  }

  void removeLinkMicUser(List<dynamic> args) async {
    state.linkMicUserList.remove(args[0]);
    if (isAnchor) {
      await refreshLinkMicList();
    }
    update(['live_player_link_mic', 'live_player_status', 'link_mic_apply']);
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
        showConfirmDialog(
          context: Get.context!,
          title: '申请连麦',
          content: '确定要申请连麦吗？',
          onConfirm: () {
            LiveMessageUtil.sendMessage(
              groupId: state.liveId.toString(),
              message: "1",
              type: 998,
            );
            state.isApplyingLinkMic = true;
          },
        );
      } else {
        Get.bottomSheet(
          Container(
            color: Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text('切换摄像头'),
                  onTap: () {
                    state.camera = state.camera == 0 ? 1 : 0;
                    callWebViewMethod('switchCamera', {'index': state.camera});
                    Get.back();
                  },
                ),
                // ListTile(
                //   title: Text(state.isCamera ? '关闭摄像头' : '开启摄像头'),
                //   onTap: () {
                //     state.isCamera = !state.isCamera;
                //     callWebViewMethod('enableCamera', {
                //       'enable': !state.isCamera,
                //     });
                //     Get.back();
                //   },
                // ),
                ListTile(
                  title: Text(state.isMicrophone ? '关闭麦克风' : '开启麦克风'),
                  onTap: () {
                    state.isMicrophone = !state.isMicrophone;
                    callWebViewMethod('enableMicrophone', {
                      'enable': !state.isMicrophone,
                    });
                    Get.back();
                  },
                ),
                ListTile(
                  title: Text('取消连麦'),
                  onTap: () async {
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
                        update(['live_player_link_mic']);

                        Get.back();
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      }
    }
  }

  /// 刷新连麦列表
  refreshLinkMicList() async {
    await Get.find<LivePlayMicroController>().init(
      state.linkMicWaitingList,
      state.linkMicUserList,
      Get.arguments['id'],
    );
  }

  void connectionStatusChange(List<dynamic> args) {
    var agr = args[0];
    state.loading['status'] = agr['status'];
    switch (agr['status']) {
      case 'connecting':
        state.loading['title'] = '正在连接';
        break;
      case 'connected':
        state.loading['title'] = '连接成功';
        break;
    }
    if (agr['status'] == 'disconnected') {
      state.loading['title'] = '连接断开';
    }
    if (agr['status'] == 'reconnecting') {
      state.loading['title'] = '重新连接中';
    }
    if (agr['status'] == 'failed') {
      state.loading['title'] = '连接失败';
    }
    update(['live_player_status']);
  }

  void toDetail(id) {
    Get.toNamed(AppRouters.mall_goods_detail, arguments: id);
  }

  void receiveRedBag(id) async {
    try {
      var data = await LiveApi.grabRedEnvelopes(id);
      EasyLoading.showToast("抢红包成功，领取金额${data['data'] ?? 0}元");
      state.redBag.remove(id);
      update(['live_player_lucky_bag']);
    } catch (e) {
      showError(e, "领取红包失败");
    }
  }
}
