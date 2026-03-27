import 'dart:math';
import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/widgets.dart';
import 'package:live/wigets/view.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/page/live/play/gift/view.dart';
import 'package:live/page/live/play/micro/view.dart';
import 'package:live/page/live/play/goods/view.dart';
import 'package:live/page/live/play/red_bag/view.dart';
import 'package:live/page/live/play/lucky_bag/view.dart';
import 'package:live/page/live/play/gift/controller.dart';
import 'package:live/page/live/play/micro/controller.dart';
import 'package:live/page/live/play/goods/controller.dart';
import 'package:live/page/live/play/weigets/player_view.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:tencent_cloud_chat_sdk/enum/log_level_enum.dart';
import 'package:tencent_cloud_chat_sdk/enum/offlinePushInfo.dart';
import 'package:tencent_cloud_chat_sdk/enum/V2TimSDKListener.dart';
import 'package:tencent_cloud_chat_sdk/models/v2_tim_message.dart';
import 'package:tencent_cloud_chat_sdk/tencent_im_sdk_plugin.dart';
import 'package:tencent_cloud_chat_sdk/enum/message_elem_type.dart';
import 'package:tencent_cloud_chat_sdk/enum/message_priority_enum.dart';
import 'package:tencent_cloud_chat_sdk/models/v2_tim_value_callback.dart';
import 'package:tencent_cloud_chat_sdk/enum/V2TimAdvancedMsgListener.dart';
import 'package:tencent_cloud_chat_sdk/models/v2_tim_message_receipt.dart';
import 'package:tencent_cloud_chat_sdk/models/v2_tim_msg_create_info_result.dart';

class LivePlayController extends GetxController {
  late int liveId;
  var name = "".obs;
  var cover_img = "".obs;
  var is_like = 0.obs;
  // 是否是主播
  var isAnchor = false.obs;
  var anchor_id = 0.obs;

  /// 置顶商品
  var topGoodsId = 0;

  /// 推流地址
  var streaming_url = "";

  /// 观看地址
  var rtmp = '';

  /// 在线人数
  var personNum = 0.obs;

  /// 是否准备好推流
  var isReady = false.obs;

  /// 是否在直播中 上麦用户
  var isLiveing = false.obs;
  var userService = Get.find<UserService>();

  get userId => userService.user.value.uid;
  get user => userService.user.value;

  Timer? personTimer;
  Timer? giftTimer;

  var messageList = <V2TimMessage>[].obs;

  var isPlayingGift = false.obs;
  var currentGiftUrl = "".obs;

  /// 礼物队列
  var playingGiftList = [].obs;

  /// 热销商品
  var hotGoods = {}.obs;

  // 红包
  var redBag = {}.obs;
  // 福袋
  var fudai = {}.obs;

  var mute = false;

  var remoteUser = [].obs;
  var banned_words = [];

  var verifyTimer;

  var checking = false;
  var live_verification_count = 0;

  late PlayerViewController playerViewController;

  @override
  void onInit() async {
    playerViewController = PlayerViewController();
    liveId = Get.arguments['id'];
    isAnchor.value = Get.arguments['isAnchor'] ?? false;
    isLiveing.value = Get.arguments['isAnchor'] ?? false;
    update();
    giftTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (playingGiftList.isNotEmpty && !isPlayingGift.value) {
        //取第一条进行播放
        var gift = playingGiftList.first;
        currentGiftUrl.value = gift['file'];
        isPlayingGift.value = true;
        print("准备播放礼物动画，URL: ${currentGiftUrl.value}");
        update(['gift_animation']);
      }
    });
    await initImSdk();
    await getRoomInfo();

    super.onInit();
  }

  Future<void> getRoomInfo() async {
    var resp = await LiveApi.getLiveRoomDetail(liveId);
    name.value = resp['name'];
    cover_img.value = resp['cover_img'];
    is_like.value = resp['is_like'];
    anchor_id.value = resp['anchor_id'];
    streaming_url = resp['streaming_url'];
    rtmp = resp['rtmp'];
    banned_words = (resp['banned_words'] ?? "").split(",");
    redBag.value = resp['red'].isNotEmpty ? resp['red'] : {};
    fudai.value = resp['fudai'].isNotEmpty ? resp['fudai'] : {};
    hotGoods.value = resp['hotGoods'].isNotEmpty ? resp['hotGoods'] : {};
    mute = resp['is_mute'] == 1;
    var config = await LiveApi.getLiveConfig();
    if (config['live_status'] == 1 && !isAnchor.value) {
      live_verification_count = config['live_verification_count'];
      var live_verification_time = config['live_verification_time'] == 0
          ? config['live_verification_time']
          : config['max_live'];
     var time = randomInt(live_verification_time, config['max_live']);
      verifyTimer = Timer.periodic(Duration(seconds: time), (timer) async {
        if (live_verification_count > 0) {
          live_verification_count--;
         checking = true;
          await showRandomCodeDialog(
            Get.context!,
            onConfirm: (bool isSuccess) {
              if (!isSuccess) {
                Navigator.pop(Get.context!);
                Navigator.pop(Get.context!);
                checking = true;
              } else {
                Navigator.pop(Get.context!);
              }
              checking = false;
            },
          );
        }else{
          verifyTimer?.cancel();
        }
      });
    }
  }

  int randomInt(int min, int max) {
  final random = Random();
  return min + random.nextInt(max - min + 1);
}

  Future<void> initImSdk() async {
    // 1. 从即时通信 IM 控制台获取应用 SDKAppID。
    int sdkAppID = 1600132143;
    // 2. 添加 V2TimSDKListener 的事件监听器，sdkListener 是 V2TimSDKListener 的实现类
    V2TimSDKListener sdkListener = V2TimSDKListener(
      onConnectFailed: (int code, String error) {
        // 连接失败的回调函数
        // code 错误码
        // error 错误信息
        print("IM 连接失败: $error,错误代码:${code}");
      },
      onConnectSuccess: () {
        // SDK 已经成功连接到腾讯云服务器
      },
      onConnecting: () {
        // SDK 正在连接到腾讯云服务器
      },
      onKickedOffline: () {
        // 当前用户被踢下线，此时可以 UI 提示用户，并再次调用 V2TIMManager 的 login() 函数重新登录。
      },
      onSelfInfoUpdated: (info) {},
      onUserSigExpired: () {
        // 在线时票据过期：此时您需要生成新的 userSig 并再次调用 V2TIMManager 的 login() 函数重新登录。
      },
      onUserStatusChanged: (userStatusList) {
        //用户状态变更通知
        //userStatusList 用户状态变化的用户列表
        //收到通知的情况：订阅过的用户发生了状态变更（包括在线状态和自定义状态），会触发该回调
        //在 IM 控制台打开了好友状态通知开关，即使未主动订阅，当好友状态发生变更时，也会触发该回调
        //同一个账号多设备登录，当其中一台设备修改了自定义状态，所有设备都会收到该回调
      },
    );
    // 3.初始化SDK
    var initSDKRes = await TencentImSDKPlugin.v2TIMManager.initSDK(
      sdkAppID: sdkAppID, // SDKAppID
      loglevel: LogLevelEnum.V2TIM_LOG_ALL, // 日志登记等级
      listener: sdkListener, // 事件监听器
    );

    if (initSDKRes.code == 0) {
      print('initSDKRes: ${initSDKRes.code}');
    }
    print("userSig: ${userService.user.value.userSig}");
    var data = await TencentImSDKPlugin.v2TIMManager.login(
      userID: userId.toString(),
      userSig: userService.user.value.userSig ?? '',
    );
    if (data.code != 0) {
      EasyLoading.showError("IM 加载失败 请重新进入直播间");
    }
    print("login: ${data.code}");
    var joinGroupRes = await TencentImSDKPlugin.v2TIMManager.joinGroup(
      groupID: liveId.toString(),
      message: "${user.nickname}加入直播间",
    );
    if (joinGroupRes.code != 0) {
      EasyLoading.showError("IM 加载失败 请重新进入直播间");
    }
    print("joinGroup: ${joinGroupRes.code}");

    /// 拉去群组历史消息
    var historyMessageList = await TencentImSDKPlugin.v2TIMManager
        .getMessageManager()
        .getGroupHistoryMessageList(
          groupID: liveId.toString(),
          count: 10,
          lastMsgID: null,
        );

    if (historyMessageList.code == 0) {
      messageList.addAll(historyMessageList.data ?? []);
    }

    /// 消息监听
    V2TimAdvancedMsgListener listener = V2TimAdvancedMsgListener(
      onRecvC2CReadReceipt: (List<V2TimMessageReceipt> receiptList) {
        //单聊已读回调
      },
      onRecvMessageModified: (V2TimMessage message) {
        // msg 为被修改之后的消息对象
      },
      onRecvMessageReadReceipts: (List<V2TimMessageReceipt> receiptList) {
        //群聊已读回调
        receiptList.forEach((element) {
          element.groupID; // 群id
          element.msgID; // 已读回执消息 ID
          element.readCount; // 群消息最新已读数
          element.unreadCount; // 群消息最新未读数
          element.userID; //  C2C 消息对方 ID
        });
      },
      onRecvMessageRevoked: (String messageid) {
        // 在本地维护的消息中处理被对方撤回的消息
      },
      onRecvNewMessage: (V2TimMessage message) async {
        if (message.groupID == liveId.toString()) {
          messageList.add(message);
          // 处理文本消息
          print(
            "收到消息: ${message.customElem?.desc} ${message.textElem?.text} ${message?.cloudCustomData}",
          );
          if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_TEXT) {
            message.textElem?.text;
          }
          // 使用自定义消息
          if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_CUSTOM) {
            message.customElem?.data;
            message.customElem?.desc;
            message.customElem?.extension;
            print(
              "收到消息: ${message.customElem?.desc} ${message.customElem?.data} ",
            );
            try {
              var messageData = json.decode(message.customElem?.data ?? '');
              if (messageData['type'] == 'gift') {
                playingGiftList.add(json.decode(messageData['data']));
              }
              if (messageData['type'] == 'new_lucky_bag') {
                var data = messageData['data'];
                showLuckBagDialog(data['id']);
                fudai.value = data;
              }
              if (messageData['type'] == 'red_bag') {
                var data = messageData['data'];
                showRebBag(data['id'], data['title']);
                redBag.value = data;
              }
              if (messageData['type'] == 'hotGoods') {
                var data = messageData['data'];
                hotGoods.value = data;
              }
              if (messageData['type'] == 'invitationUser' &&
                  userId.toString() == messageData['data']) {
                showConfirmDialog(
                  context: Get.context!,
                  title: '申请连麦',
                  content: '确定要申请连麦吗？',
                  onConfirm: () {
                    isLiveing.value = true;
                    Get.back();
                  },
                );
              }

              /// 解除连麦
              if (messageData['type'] == 'releaseUser' &&
                  userId.toString() == messageData['data']) {
                isLiveing.value = false;
              }

              /// 开始直播
              if (messageData['type'] == 'start' && !isAnchor.value) {
                playerViewController.refresh();
              }

              /// 开始直播
              if (messageData['type'] == 'stop' && !isAnchor.value) {
                playerViewController.stop();
              }

              ///禁言
              if (messageData['type'] == 'mute') {
                var uid = messageData['data']['uid'];
                if (userId.toString() == uid) {
                  mute = messageData['data']['is_mute'] == '1';
                  mute
                      ? EasyLoading.showToast("你已被禁言")
                      : EasyLoading.showToast("你已被解除禁言");
                }
              }
            } catch (e) {
              showError(e, "处理自定义消息失败");
            }
          }
        }
      },
    );

    TencentImSDKPlugin.v2TIMManager.getMessageManager().addAdvancedMsgListener(
      listener: listener,
    );

    var groupManager = TencentImSDKPlugin.v2TIMManager.getGroupManager();
    personTimer = Timer.periodic(Duration(seconds: 5), (timer) async {
      var onlineMemberCount = await groupManager.getGroupOnlineMemberCount(
        groupID: liveId.toString(),
      );
      personNum.value = onlineMemberCount.data ?? 0;
    });
  }

  @override
  Future<void> onClose() async {
    giftTimer?.cancel();
    personTimer?.cancel();
    await TencentImSDKPlugin.v2TIMManager.quitGroup(groupID: liveId.toString());
    await TencentImSDKPlugin.v2TIMManager.logout();
    await TencentImSDKPlugin.v2TIMManager.unInitSDK();
    super.onClose();
  }

  ///显示小黄车
  void showGoods() async {
    await showAppBottomSheet(
      Get.context!,
      LivePlayGoodsView(),
      initController: () async {
        await Get.find<LivePlayGoodsController>().init(topGoodsId, liveId);
      },
    );
  }

  /// 显示礼物弹窗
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
        if (mute) {
          EasyLoading.showToast("你已被禁言");
          return;
        }
        playingGiftList.add(data);
        sendCustomMessage(json.encode(data), 'gift');
      } catch (e) {
        showError(e, "显示礼物弹窗失败");
      }
    }
  }

  void followLive() async {
    try {
      EasyLoading.show();
      var isLike = is_like.value == 1 ? 0 : 1;
      await LiveApi.followTheAnchor(id: anchor_id.value, status: isLike);
      is_like.value = isLike;

      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "关注直播间失败");
    }
  }

  /// 发送普通消息
  Future<void> sendMessage(String text) async {
       if (mute) {
          EasyLoading.showToast("你已被禁言");
          return;
        }

        //敏感词过滤
        for (var word in banned_words) {
          if (text.contains(word) && word.isNotEmpty) {
            EasyLoading.showToast("消息中包含敏感词");
            return;
          }
        }
    V2TimValueCallback<V2TimMsgCreateInfoResult> createTextMessageRes =
        await TencentImSDKPlugin.v2TIMManager
            .getMessageManager()
            .createTextMessage(
              text: text, // 文本信息
            );
    if (createTextMessageRes.code == 0) {
      // 发送文本消息
      // 在sendMessage时，若只填写receiver则发个人用户单聊消息
      //                 若只填写groupID则发群组消息
      //                 若填写了receiver与groupID则发群内的个人用户，消息在群聊中显示，只有指定receiver能看见
      String? id = createTextMessageRes.data?.id;
      V2TimValueCallback<V2TimMessage> sendMessageRes = await TencentImSDKPlugin
          .v2TIMManager
          .getMessageManager()
          .sendMessage(
            id: id,
            receiver: anchor_id.value.toString(), // 接收人id
            groupID: liveId.toString(), // 接收群组id
            priority: MessagePriorityEnum.V2TIM_PRIORITY_DEFAULT, // 消息优先级
            onlineUserOnly:
                false, // 是否只有在线用户才能收到，如果设置为 true ，接收方历史消息拉取不到，常被用于实现“对方正在输入”或群组里的非重要提示等弱提示功能，该字段不支持 AVChatRoom。
            isExcludedFromUnreadCount: false, // 发送消息是否计入会话未读数
            isExcludedFromLastMessage: false, // 发送消息是否计入会话 lastMessage
            needReadReceipt:
                false, // 消息是否需要已读回执（只有 Group 消息有效，6.1 及以上版本支持，需要您购买旗舰版或企业版套餐）
            offlinePushInfo: OfflinePushInfo(), // 离线推送时携带的标题和内容
          );
      if (sendMessageRes.code == 0) {
        messageList.add(sendMessageRes.data!);
      } else {
        showError(sendMessageRes.desc, "发送消息失败");
      }
    }
  }

  /// 发送自定义消息
  Future<void> sendCustomMessage(String data, String type) async {
    var message = {};
    message['type'] = type;
    message['data'] = data;
    var createCustomMessageRes = await TencentImSDKPlugin.v2TIMManager
        .getMessageManager()
        .createCustomMessage(data: json.encode(message));
    if (createCustomMessageRes.code == 0) {
      String? id = createCustomMessageRes.data?.id;
      V2TimValueCallback<V2TimMessage> sendCustomMessageRes =
          await TencentImSDKPlugin.v2TIMManager.getMessageManager().sendMessage(
            id: id,
            receiver: anchor_id.value.toString(),
            groupID: liveId.toString(),
            priority: MessagePriorityEnum.V2TIM_PRIORITY_DEFAULT,
            onlineUserOnly: false,
            isExcludedFromUnreadCount: false,
            isExcludedFromLastMessage: false,
            needReadReceipt: false,
            offlinePushInfo: OfflinePushInfo(),
            cloudCustomData: "",
          );
      if (sendCustomMessageRes.code == 0) {
        messageList.add(sendCustomMessageRes.data!);
      } else {
        showError(sendCustomMessageRes.desc, "发送自定义消息失败");
      }
    }
  }

  void giftComlete() {
    //删除第一条礼物
    if (playingGiftList.isNotEmpty) {
      playingGiftList.removeAt(0);
      isPlayingGift.value = false;
      update(['gift_animation']);
    }
  }

  showRebBag(id, title) async {
    if (checking) {
      return;
    }
    await showAppDialog(
      Get.context!,
      RedBagView(
        id: id ?? 0,
        title: title ?? '',
        changeStatus: (isSuccess) {
          if (isSuccess) {
            redBag.value = {};
          }
        },
      ),
    );
  }

  showLuckBagDialog(id) async {
    /// 如果在直播验证中不自动弹出福袋 和 红包
    if (checking) {
      return;
    }
    await showAppDialog(
      Get.context!,
      LuckyBagView(
        id: id ?? 0,
        changeStatus: (isSuccess) {
          if (isSuccess) {
            fudai.value = {};
          }
        },
      ),
    );
  }

  void toDetail(id) {
    Get.toNamed(AppRouters.mall_goods_detail, arguments: {'id': id});
  }

  void showUserList() {
    showAppBottomSheet(
      Get.context!,
      LivePlayMicroView(
        mute: (type, uid) {},
        invitationUser: (user) {
          sendCustomMessage(user['Member_Account'], "invitationUser");
        },
        releaseUser: (user) {
          sendCustomMessage(user['Member_Account'], "releaseUser");
        },
      ),
      initController: () async {
        await Get.find<LivePlayMicroController>().init(liveId);
        Get.find<LivePlayMicroController>().setRemoteUser(remoteUser);
      },
    );
  }

  void setRemoteUser(var list) {
    remoteUser.value = list;
    Get.find<LivePlayMicroController>().setRemoteUser(list);
  }

  void exitMicro() {
    isLiveing.value = false;
    EasyLoading.showSuccess("退出连麦成功");
  }

  void toReport() {
    Get.toNamed(AppRouters.setting_comments, arguments: "直播间举报");
  }

  void muteUser(String? userId) async {
    try {
      showConfirmDialog(context: Get.context!, title: "禁言", content: "确定要禁言Id为${userId}的用户吗？", onConfirm: () async {
        EasyLoading.show();
        await LiveApi.muteUser(userId, 1, liveId);
        EasyLoading.dismiss();
      });
    } catch (e) {
      showError(e, "禁言失败");
    }
  } 
}
