import 'dart:async';
import 'package:get/get.dart';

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

  // var liveParams = '';


  /// 在线用户 id 列表 Set
  var remoteUserList = [];

  /// 连麦列表等待处理
  var linkMicWaitingList = {};

  /// 麦上用户 id 列表 Set
  var linkMicUserList = Set();

  /// 是否在申请连麦
  var isApplyingLinkMic = false;

  /// 主播是否正常推流
  var isHealthy = true;

  ///相机
  var camera = 0;

  /// 是否开启麦克风
  var isMicrophone = true;

  /// 是否开启摄像头
  var isCamera = true;


  var loading = {
    "status" : "connecting",
    "title": "正在加载"
  };

   var hotGoods = {};
    /// 福袋列表
   var luckyBag = {};

   var redBag = {};


   /// 已完成消息任务的福袋
   var messageTaskLuckyBagIds = Set();

   var isLoading = false;

   var gz_id = 0;

  /// 美颜
  var whiteningLevel = 0.0;
  /// 磨皮
  var smoothnessLevel = 0.0;
  /// 频道类型
  var channelProfile = 'interactive_live'.obs;

  var voice_chat = 0;

  var checking = false;
  var checkcount = 0;

  var personNum = 0;

  var hisLuckIds = Set();

  var hisRedIds = Set();

  var role = 'live';

  var cameras = [];

  var deviceId = '';

  var live_status = 0;  //live 观众  interactive 主播
  var virtual_human = 0;

  /// 敏感词列表
  var sensitiveWords = [];

  var is_mute = 0;


  }
