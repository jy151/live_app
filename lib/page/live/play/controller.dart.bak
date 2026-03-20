import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/wigets/view.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/config/app_config.dart';
import 'package:live/page/live/play/ws.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/utils/live_message.dart';
import 'package:live/page/live/play/state.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/service/live_service.dart';
import 'package:video_player/video_player.dart';
import 'package:live/page/live/play/gift/view.dart';
import 'package:live/page/live/play/micro/view.dart';
import 'package:live/page/live/play/goods/view.dart';
import 'package:live/page/live/play/red_bag/view.dart';
import 'package:live/page/live/play/lucky_bag/view.dart';
import 'package:live/page/live/play/gift/controller.dart';
import 'package:live/page/live/play/micro/controller.dart';
import 'package:live/page/live/play/goods/controller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/live/play/lucky_bag/controller.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class LivePlayController extends GetxController with WidgetsBindingObserver {
  final state = LivePlayState();

  final Logger _logger = Logger();
  static const _channel = EventChannel('com.wangtuo.mall/message');
  StreamSubscription? _subscription;
  LiveWss? live;

  FocusNode focusNode = FocusNode();
  TextEditingController messageController = TextEditingController();
  final AuthService _authService = Get.find<AuthService>();
  final UserService _userService = Get.find<UserService>();
  final LiveService _liveService = Get.find<LiveService>();

  ScrollController scrollController = ScrollController();

  InAppWebViewController? webViewController;

  Timer? luckyBagTimer;

  VideoPlayerController? videoController;

  URLRequest? urlRequest;

  /// 是否是主播
  var isAnchor = false.obs;
  var isPermissionIng = false.obs;
  var isMic = false.obs;

  var checkTimer;

  @override
  void onInit() async {
    final isInited = await LiveMessageUtil.isInited();
    try {
      if (!isInited) {
        await LiveMessageUtil.initSdk(
          appId: AppConfig.aliLiveMessageAppId,
          appSign: AppConfig.aliLiveMessageAppSign,
        );
      }

      _logger.i('直播消息 SDK 初始化成功');
    } catch (e) {
      // showError(e, "初始化直播消息 SDK失败");
      _logger.e('初始化直播消息 SDK失败: $e');

      // rethrow;
    }
    await checkPermission();
    await _userService.syncUserInfo();
    state.liveId = Get.arguments['id'] ?? 0;
    state.channelProfile.value =
        Get.arguments['channelProfile'] ?? "interactive_live";
    state.role = Get.arguments['role'] ?? "live";
    isMic.value = Get.arguments['isMic'] ?? false;
    try {
      await Permission.camera.request();
      await Permission.microphone.request();
    } catch (e) {
      print(e);
    }
    if (_authService.isLogin.value) {
      await _liveService.login(
        _userService.user.value.uid?.toString() ?? '',
        _userService.user.value.nickname ?? '暂无用户名',
        _userService.user.value.avatar ?? '',
      );
    }

    live = LiveWss(
      messageCallback: (messageType, data) =>
          messageCallback(messageType, data),
    );

    ///删除过期福袋
    luckyBagTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (state.luckyBag.keys.isNotEmpty) {
        for (var item in state.luckyBag.values) {
          if (state.is_mute == 1) {
            return;
          }
          var now = DateTime.now().millisecondsSinceEpoch;
          if ((item['end_lucky_bag_time'] ?? 0) * 1000 < now) {
            state.luckyBag.remove(item['id']);
            update(['live_player_lucky_bag']);
          }
        }
        if (state.redBag.keys.isNotEmpty) {
          if (state.is_mute == 1) {
            return;
          }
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

    await getRoomDetail();
    await getRecentMessages();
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
    live?.init(state.liveId!);

    /// 获取直播间礼物列表
    state.giftList = await LiveApi.getLiveGiftList() ?? [];
    if (state.live_status == 103 || !isMic.value) {
      await rePlay();
    } else {
      await reloadLive();
    }

    update();
    update(['live_player_back']);

    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  /// 页面加载完成
  void initComplete() async {
    startLive();
  }

  Future<void> startLive() async {
    await callWebViewMethod('startLive', {
      'channelProfile': state.channelProfile.value,
    });
  }

  reloadLive() async {
    var params = <String, String>{
      "appId": AppConfig.aliLiveConnectAppId, //阿里云appId.
      "appKey": AppConfig.aliLiveConnectAppKey, //阿里云appKey
      'userId': _userService.user.value.uid!.toString(),
      'channelId': state.liveId.toString(),
      'anchorId': state.anchor_id.toString(),
      'channelProfile': state.channelProfile.value,
      'role': state.role,
      "licenseKey": AppConfig.aliLiveBeauty, //🈚美颜
    };
    // Url 参数

    final uri = Uri(
      queryParameters: params.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );

    urlRequest = URLRequest(
      url: WebUri("${AppConfig.baseApi}/live/?${uri.query}"),
    );

    update(['live_player_back']);
  }

  ///重新播放
  Future<void> rePlay() async {
    state.playingError = false;
    update();
    videoController?.dispose();
    var url = state.m3u8 ?? '';
    videoController = VideoPlayerController.networkUrl(Uri.parse(url))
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
      videoController?.setLooping(true);
      await videoController?.play();
    } catch (e) {
      state.playingError = true;
    }

    update();
  }

  void messageCallback(String messageType, dynamic data) async {
    /// 置顶商品
    if (messageType == 'hotGoods') {
      var goods = await GoodsApi.getGoodsDetail(data['id']);
      state.hotGoods = goods;
      state.topGoodsId = data['id'];
      update(['live_player_hot_goods']);
    }

    ///福袋
    if (messageType == 'new_lucky_bag' && !isAnchor.value) {
      state.luckyBag[data['id']] = data;
      if (!state.hisLuckIds.contains(data['id'])) {
        showLuckBagDialog(data['id']);
      }
      state.hisLuckIds.add(data['id']);
      update(['live_player_lucky_bag']);
    }
    if (messageType == 'ping') {
      state.personNum = data['num_people'] + state.virtual_human;
      state.is_mute = data['is_mute'] ?? 0;
      update(['live_player_person_num']);
    }

    if (messageType == 'new_red_envelope' && !isAnchor.value) {
      state.redBag[data['id']] = data;
      if (!state.hisRedIds.contains(data['id'])) {
        showRebBag(data['id'], data['title']);
      }
      state.hisRedIds.add(data['id']);
      update(['live_player_lucky_bag']);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState status) async {
    if (status == AppLifecycleState.paused) {
      print('扫码页切后台，关闭相机');
    } else if (status == AppLifecycleState.resumed) {
      /// 切出刷新
      await reloadLive();
      // await startLive();
    }
  }

  void initWebViewController(InAppWebViewController? controller) async {
    webViewController = controller;

    ///开启直播
  }

  ///调用wevview 方法
  /// 仅支持 async / Promise 的 WebView 方法
  Future<dynamic> callWebViewMethod(
    String method,
    Map<String, dynamic>? params,
  ) async {
    if (webViewController == null) {
      _logger.w('WebViewController is null, cannot call $method');
      return null;
    }
    final js =
        '''
    (async function () {
      const fn = window['$method'];
      if (typeof fn !== 'function') {
        throw new Error('JS method "$method" is not defined');
      }

      const result = fn(${jsonEncode(params ?? {})});

      if (!(result instanceof Promise)) {
        throw new Error('JS method "$method" must return a Promise');
      }

      return await result;
    })();
  ''';

    try {
      return await webViewController!.evaluateJavascript(source: js);
    } catch (e) {
      _logger.e('Error calling WebView async method $method: $e');

      if (e.toString().contains('disposed')) {
        _logger.w('WebViewController was disposed, ignoring error');
        return null;
      }
      rethrow;
    }
  }

  Future<void> checkPermission() async {
    /// 只有安卓需要检查权限
    if (!GetPlatform.isAndroid) {
      return;
    }
    try {
      isPermissionIng.value = true;
      // 检查相机权限
      var cameraStatus = await Permission.camera.status;
      if (!cameraStatus.isGranted) {
        if (cameraStatus.isPermanentlyDenied) {
          EasyLoading.showError('请在设置中授予相机权限');
          await openAppSettings();
          Get.back();
          return;
        }
        Get.snackbar('请授予相机权限', '因为和主播连麦需要使用相机', backgroundColor: Colors.white);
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
        Get.snackbar(
          '请授予麦克风权限',
          '因为和主播连麦需要使用麦克风',
          backgroundColor: Colors.white,
        );
        var microphonePermission = await Permission.microphone.request();

        if (!microphonePermission.isGranted) {
          EasyLoading.showError('请授予麦克风权限');
          Get.back();
          return;
        }
      }
    } finally {
      isPermissionIng.value = false;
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
    }
  }

  /// 获取直播间详情消息
  Future<void> getRoomDetail() async {
    ///直播间基本消息
    var liveRoomDetail = await LiveApi.getLiveRoomDetail(state.liveId!);
    state.sensitiveWords = (liveRoomDetail['banned_words'] ?? '').split(',');
    state.avatar = liveRoomDetail['anchor_img'];
    state.name = liveRoomDetail['name'];
    state.m3u8 = liveRoomDetail['live_status'] == 103
        ? liveRoomDetail['url']
        : liveRoomDetail['m3u8'];
    // state.m3u8 = true
    //     ?"https://wangtuooss.oss-cn-shanghai.aliyuncs.com/mp4/c154e250-1814-43fc-8957-b67063cacab2_2_2026-03-01-20:56:25.mp4"
    //     : liveRoomDetail['m3u8'];
    state.live_status = liveRoomDetail['live_status'];
    state.gz_id = liveRoomDetail['anchor_id'];
    state.anchor_id = liveRoomDetail['uid'];
    state.isLike = liveRoomDetail['is_like'];
    state.voice_chat = liveRoomDetail['voice_chat'];
    state.virtual_human = liveRoomDetail['virtual_human'] ?? 0;

    var config = await LiveApi.getLiveConfig();
    _logger.i('直播间配置: $config');
    isAnchor.value =
        _userService.user.value.uid?.toString() == state.anchor_id.toString();
    if (config['live_verification_count'] > 0) {
      var timeMinutes =
          config['live_verification_time'] / config['live_verification_count'];
      checkTimer = Timer.periodic(Duration(minutes: timeMinutes), (
        // checkTimer = Timer.periodic(Duration(seconds: 10), (
        timer,
      ) async {
        if (timeMinutes == 0) {
          return;
        }
        if (liveRoomDetail['live_status'] != 103 &&
            !state.checking &&
            !isAnchor.value) {
          state.checking = true;
          await showRandomCodeDialog(
            Get.context!,
            onConfirm: (bool isSuccess) {
              if (!isSuccess) {
                Navigator.pop(Get.context!);
                Navigator.pop(Get.context!);
                state.checking = true;
              } else {
                Navigator.pop(Get.context!);
              }
              state.checking = false;
            },
          );
        }
      });
    }

    update();
    update(['live_player_status', 'live_player_back', 'live_player_play_mode']);
  }

  ///发送消息
  Future<void> sendMessage(String message) async {
    try {
      if (state.is_mute == 1) {
        EasyLoading.showError('您已被禁言');
        return;
      }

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
      // for (var i = 0; i < state.recentMessages.length; i++) {
      //   var message = state.recentMessages[i];
      //     for (var word in state.sensitiveWords) {
      //     //删除敏感词
      //     String data =message['data'] as String;
      //     if(word != '' && data.contains(word)  ){
      //       state.recentMessages.removeAt(i);
      //       break;
      //     }
      //   }
      // }
      state.recentMessages.removeWhere((element) {
        for (var word in state.sensitiveWords) {
          if (word != '' && element['data'].contains(word)) {
            return true;
          }
        }
        return false;
      });
      update();

      ///滚动到最底部
      Future.delayed(Duration(milliseconds: 30), () {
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
        if (messageJson['type'] == 998 && !state.isApplyingLinkMic) {
          try {
            var userId = messageJson['data'];
            if (_userService.user.value.uid?.toString() != userId) {
              return;
            }
            state.isApplyingLinkMic = true;
            await showConfirmDialog(
              context: Get.context!,
              title: "主播邀请上麦",
              content: "主播邀请你上麦，确定要上麦吗？",
              onConfirm: () async {
                if (_userService.user.value.uid?.toString() == userId) {
                  Navigator.pop(Get.context!);
                  Future.delayed(Duration(milliseconds: 1000), () async {
                    state.channelProfile.value = "communication";
                    await startLive();
                  });
                }
              },
            );
          } finally {
            state.isApplyingLinkMic = false;
          }
        }

        ///踢下麦
        if (messageJson['type'] == 997) {
          var userId = messageJson['data'];
          if (_userService.user.value.uid?.toString() != userId) {
            return;
          }

          Future.delayed(Duration(milliseconds: 1000), () async {
            state.channelProfile.value = "interactive_live";
            await startLive();

            update(['live_player_back']);
          });
        }

        for (var word in state.sensitiveWords) {
          if (word != '' &&
              messageJson['data'].contains(word) &&
              messageJson['sender']['userId'] !=
                  _userService.user.value.uid.toString()) {
            return;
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
      await LiveApi.followTheAnchor(id: state.gz_id, status: isLike);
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
        if (state.is_mute == 1) {
          EasyLoading.showError('您已被禁言');
          return;
        }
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

  void clearMicUser() {
    state.linkMicUserList.clear();
    state.isApplyingLinkMic = false;
    update(['live_player_link_mic']);
    update();
  }

  @override
  void onClose() async {
    checkTimer?.cancel();

    if (state.liveId != null && isAnchor.value) {
      await LiveApi.stopRecording(state.liveId!);
    }
    await videoController?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    live?.close();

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

  // void showLuckyBag(id) async {
  // await showAppBottomSheet(
  //   Get.context!,
  //   LuckyBagView(),
  //   initController: () async {
  //     await Get.find<LuckyBagController>().init(
  //       id,
  //     );
  //   },
  // );
  // }

  /// 退出直播间（带确认对话框）
  Future<void> exitLive() async {
    var result = await showConfirmDialog(
      context: Get.context!,
      title: '确认退出',
      content: isAnchor.value ? '是否停止直播？' : '确定要离开直播间吗？',
      onConfirm: () async {
        // 先调用 leaveChannel，然后再关闭页面
        try {
          await callWebViewMethod('destroySdk', null);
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

  void showLinkMic() {
    ///如果是主播则打开的是连麦申请列表，用户则发送连麦申请
    if (isAnchor.value) {
      showAppBottomSheet(
        Get.context!,
        LivePlayMicroView(
          mute: (type, uid) {
            var data = {
              "type": type == 1 ? "mute" : "unmute",
              "data": {"liveId": state.liveId, "uid": uid},
            };
            live!.sendMessage(data);
          },
        ),
        initController: () async {
          await refreshLinkMicList();
        },
      );
    } else {
      if (!state.linkMicUserList.contains(state.anchor_id.toString())) {
        EasyLoading.showToast('主播不在线');
        return;
      }
      if (!state.isApplyingLinkMic) {
        showConfirmDialog(
          context: Get.context!,
          title: '申请连麦',
          content: '确定要申请连麦吗？',
          onConfirm: () {
            state.isApplyingLinkMic = true;
            Get.back();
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
                    Get.back();
                  },
                ),
                ListTile(
                  title: Text(state.isMicrophone ? '关闭麦克风' : '开启麦克风'),
                  onTap: () {},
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

  showLuckBagDialog(id) async {
    /// 如果在直播验证中不自动弹出福袋 和 红包
    if (state.checking) {
      return;
    }
    await showAppDialog(
      Get.context!,
      LuckyBagView(
        id: id ?? 0,
        changeStatus: (isSuccess) {
          if (isSuccess) {
            state.luckyBag.remove(id);
            update(['live_player_lucky_bag']);
          }
        },
      ),
    );
  }

  showRebBag(id, title) async {
    /// 如果在直播验证中不自动弹出福袋 和 红包
    if (state.checking) {
      return;
    }
    await showAppDialog(
      barrierDismissible: true,
      Get.context!,
      RedBagView(
        id: id ?? 0,
        title: title ?? '',
        changeStatus: (isSuccess) {
          if (isSuccess) {
            state.redBag.remove(id);
            update(['live_player_lucky_bag']);
          }
        },
      ),
    );
  }

  /// 刷新连麦列表
  refreshLinkMicList() async {
    await Get.find<LivePlayMicroController>().init(
      state.remoteUserList,

      state.liveId!,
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
    Get.toNamed(AppRouters.mall_goods_detail, arguments: {'id': id});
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

  void setRemoteUserList(arg) {
    state.remoteUserList = arg;
    update(['live_player_end']);

    if (state.channelProfile.value == "communication" && !isAnchor.value) {
      if (!state.remoteUserList.contains(state.anchor_id.toString())) {
        Future.delayed(Duration(milliseconds: 1000), () async {
          state.channelProfile.value = "interactive_live";
          await startLive();
        });
        return;
      }
    }
  }

  ///设置美颜
  void setBeauty() async {
    var whiteningLevel = (state.whiteningLevel * 100).toInt();
    var smoothnessLevel = (state.smoothnessLevel * 100).toInt();

    await callWebViewMethod('setBeautyEffect', {
      'whiteningLevel': whiteningLevel,
      'smoothnessLevel': smoothnessLevel,
    });
  }

  Future<void> switchCamera() async {
    if (state.cameras.isEmpty) return;

    /// 相机只取第一个和最后一个
    var frontCamera = state.cameras.first;
    var backCamera = state.cameras.last;
    if (state.deviceId == frontCamera['deviceId']) {
      state.deviceId = backCamera['deviceId'];
    } else {
      state.deviceId = frontCamera['deviceId'];
    }

    callWebViewMethod("switchCamera", {"deviceId": state.deviceId});
  }

  ///设置相机列表
  void setCameraList(argument) {
    state.cameras = argument;
  }

  Future<void> exitLink() async {
    Future.delayed(Duration(milliseconds: 1000), () async {
      state.channelProfile.value = "interactive_live";
      await startLive();
      update(['live_player_back']);
    });
  }

  void upMicUser(argument) async {
    if (isAnchor.value) {
      refreshLinkMicList();
      await LiveApi.updateRecording(state.liveId, state.remoteUserList);
    }
  }

  void toReport() {
    Get.toNamed(AppRouters.setting_comments, arguments: "直播间举报");
  }

  void muteUser(sender, username) {
    if (isAnchor.value) {
      var userId = sender['sender']['userId'];

      showConfirmDialog(
        context: Get.context!,
        title: '禁言用户',
        content: '确定要禁言用户${username}吗？',
        onConfirm: () {
          var data = {
            "type": "mute",
            "data": {"liveId": state.liveId, "uid": userId},
          };
          live!.sendMessage(data);
          Get.back();
        },
      );
    }
  }
}
