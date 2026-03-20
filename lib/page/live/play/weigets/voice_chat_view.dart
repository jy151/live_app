import 'dart:math';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/service/user_service.dart';
import 'package:tencent_rtc_sdk/trtc_cloud.dart';
import 'package:tencent_rtc_sdk/trtc_cloud_def.dart';
import 'package:live/utils/generate_test_user_sig.dart';
import 'package:tencent_rtc_sdk/trtc_cloud_listener.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tencent_rtc_sdk/trtc_cloud_video_view.dart';

class VoiceChatView extends StatefulWidget {
  String streaming_url;
  String roomId;
  bool isAnchor;
  VoiceChatView({Key? key, required this.streaming_url, required this.roomId, required this.isAnchor}) : super(key: key);

  @override
  _VoiceChatViewState createState() => _VoiceChatViewState();
}

class _VoiceChatViewState extends State<VoiceChatView> {
  late TRTCCloud trtcCloud;
  final userService = Get.find<UserService>();

  get userId => userService.user.value.uid.toString();

  late String roomId;
  late String streaming_url;
  late int localViewId;
  late bool isAnchor;

  /// 远程直播用户ID
  late TRTCUser selfUser;
  var remoteUser = <String>[];
  late TRTCPublishTarget target;
  late String taskId;
  late TRTCStreamMixingConfig config;
  late TRTCStreamEncoderParam param;

  @override
  void initState() {
    roomId = widget.roomId;
    streaming_url = widget.streaming_url;
    isAnchor = widget.isAnchor;
    super.initState();
  }

  Future<void> _initTRTC(int viewId) async {
    if (GetPlatform.isAndroid &&
        (!(await Permission.camera.request().isGranted) ||
            !(await Permission.microphone.request().isGranted))) {
      return;
    }
    trtcCloud = (await TRTCCloud.sharedInstance());

    TRTCCloudListener listener = TRTCCloudListener(
      onError: (errCode, errMsg) {
        print("onError: $errCode, $errMsg");
      },
      onStartPublishMediaStream: (taskId, errCode, errMsg, extraInfo) {
        this.taskId = taskId;
      },
      onUserVideoAvailable: (userId, available) {
        setState(() {
          if (available) {
            remoteUser.add(userId);
            remoteUser = remoteUser.toSet().toList();
          } else {
            remoteUser.remove(userId);
            remoteUser = remoteUser.toSet().toList();
          }
        }); 

        if (isAnchor) {
          layoutGenerate(config, param);
          trtcCloud.updatePublishMediaStream(taskId, target, param, config);
        }
      },
    );

    trtcCloud.registerListener(listener);

    String userSig = GenerateTestUserSig.genTestSig(userId);
    trtcCloud.enterRoom(
      TRTCParams(
        sdkAppId: GenerateTestUserSig.sdkAppId,
        userId: userId,
        userSig: userSig,
        role: TRTCRoleType.anchor,
        strRoomId: roomId,
      ),
      TRTCAppScene.live,
    );
    trtcCloud.setLocalRenderParams(
      TRTCRenderParams(
        fillMode: TRTCVideoFillMode.fill,
        mirrorType: TRTCVideoMirrorType.auto,
        rotation: TRTCVideoRotation.rotation0,
      ),
    );
    trtcCloud.startLocalPreview(true, viewId);
    trtcCloud.startLocalAudio(TRTCAudioQuality.speech);

    if (isAnchor) {
      target = TRTCPublishTarget();
      target.mode = TRTCPublishMode.mixStreamToCdn;
      TRTCPublishCdnUrl cdnUrlEntity = TRTCPublishCdnUrl();
      cdnUrlEntity.rtmpUrl = streaming_url;
      cdnUrlEntity.isInternalLine = true;
      target.cdnUrlList = [cdnUrlEntity];
      param = TRTCStreamEncoderParam();
      config = TRTCStreamMixingConfig();

      layoutGenerate(config, param);
      trtcCloud.startPublishMediaStream(target, param, config);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // CDN 混流布局生成
  //
  // 规则（画布 1080×1920）：
  //   总人数 = 1（仅主播）       → 主播铺满
  //   总人数 = 2（主播 + 1）    → 左右各占一半
  //   总人数 = 奇数（≥3）       → 主播占上半部分，其余人均分下半
  //   总人数 = 偶数（≥4）       → 所有人等分网格
  // ─────────────────────────────────────────────────────────────────────────────
  void layoutGenerate(TRTCStreamMixingConfig config, TRTCStreamEncoderParam param) {
    const int W = 1080;
    const int H = 1920;

    param.videoEncodedWidth = W;
    param.videoEncodedHeight = H;
    param.videoEncodedKbps = 5000;
    param.videoEncodedFPS = 30;
    param.videoEncodedGOP = 3;
    param.audioEncodedSampleRate = 48000;
    param.audioEncodedChannelNum = 2;
    param.audioEncodedKbps = 128;
    param.audioEncodedCodecType = 2;

    config.videoLayoutList = [];

    final int total = 1 + remoteUser.length; // 主播 + 连麦人数

    if (total == 1) {
      // ── 仅主播：铺满 ──────────────────────────────────────────────────────────
      _addLayout(config, userId, 0, 0, W, H, zOrder: 0);
    } else if (total == 2) {
      // ── 2人：左右平分 ─────────────────────────────────────────────────────────
      _addLayout(config, userId,       0,     0, W ~/ 2, H, zOrder: 0);
      _addLayout(config, remoteUser[0], W ~/ 2, 0, W,     H, zOrder: 0);
    } else if (total % 2 == 1) {
      // ── 奇数人（≥3）：主播占上半，其余人均分下半 ──────────────────────────────
      final int anchorH = H ~/ 2;
      _addLayout(config, userId, 0, 0, W, anchorH, zOrder: 0);

      final int count = remoteUser.length; // 下半均分
      final int cellW = W ~/ count;
      for (int i = 0; i < count; i++) {
        _addLayout(
          config,
          remoteUser[i],
          cellW * i,
          anchorH,
          cellW * (i + 1),
          H,
          zOrder: 0,
        );
      }
    } else {
      // ── 偶数人（≥4）：所有人等分网格 ─────────────────────────────────────────
      final List<String> all = [userId, ...remoteUser];
      final int cols = _bestCols(total);
      final int rows = (total / cols).ceil();
      final int cellW = W ~/ cols;
      final int cellH = H ~/ rows;
      for (int i = 0; i < all.length; i++) {
        final int col = i % cols;
        final int row = i ~/ cols;
        _addLayout(
          config,
          all[i],
          cellW * col,
          cellH * row,
          cellW * (col + 1),
          cellH * (row + 1),
          zOrder: 0,
        );
      }
    }
  }

  /// 计算偶数人网格最佳列数（尽量接近 16:9 或 9:16 的格子比例）
  int _bestCols(int total) {
    if (total <= 2) return total;
    if (total <= 4) return 2;
    if (total <= 6) return 3;
    if (total <= 9) return 3;
    return (sqrt(total.toDouble())).ceil();
  }

  void _addLayout(
    TRTCStreamMixingConfig config,
    String uid,
    int left,
    int top,
    int right,
    int bottom, {
    int zOrder = 0,
  }) {
    TRTCVideoLayout layout = TRTCVideoLayout();
    layout.fixedVideoStreamType = TRTCVideoStreamType.big;
    layout.rect = TRTCRect(top: top, left: left, right: right, bottom: bottom);
    layout.zOrder = zOrder;
    layout.fixedVideoUser = TRTCUser(userId: uid, strRoomId: roomId);
    layout.fillMode = TRTCVideoFillMode.fill;
    config.videoLayoutList.add(layout);
  }

  Future<void> _initRemoteTRTC(int viewId, String userId) async {
    trtcCloud.startRemoteView(userId, TRTCVideoStreamType.big, viewId);
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // UI 布局（与 CDN 混流规则保持一致）
  // ─────────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final int total = 1 + remoteUser.length;

    return Scaffold(
      backgroundColor: Colors.black,
      body: _buildLayout(context, total),
    );
  }

  Widget _buildLayout(BuildContext context, int total) {
    if (total == 1) {
      return _buildFullScreen();
    } else if (total == 2) {
      return _buildSplitHorizontal();
    } else if (total % 2 == 1) {
      return _buildOddLayout();
    } else {
      return _buildEvenGrid(total);
    }
  }

  /// 1人：主播铺满
  Widget _buildFullScreen() {
    return SizedBox.expand(
      child: TRTCCloudVideoView(
        onViewCreated: (viewId) => _initTRTC(viewId),
      ),
    );
  }

  /// 2人：左右平分
  Widget _buildSplitHorizontal() {
    return Row(
      children: [
        Expanded(
          child: TRTCCloudVideoView(
            onViewCreated: (viewId) => _initTRTC(viewId),
          ),
        ),
        Expanded(
          child: TRTCCloudVideoView(
            onViewCreated: (viewId) => _initRemoteTRTC(viewId, remoteUser[0]),
          ),
        ),
      ],
    );
  }

  /// 奇数人（≥3）：主播上半铺满，其余人下半均分
  Widget _buildOddLayout() {
    return Column(
      children: [
        // 主播 – 上半
        Expanded(
          flex: 1,
          child: SizedBox.expand(
            child: TRTCCloudVideoView(
              onViewCreated: (viewId) => _initTRTC(viewId),
            ),
          ),
        ),
        // 其余人 – 下半均分
        Expanded(
          flex: 1,
          child: Row(
            children: remoteUser
                .map(
                  (user) => Expanded(
                    child: TRTCCloudVideoView(
                      onViewCreated: (viewId) => _initRemoteTRTC(viewId, user),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  /// 偶数人（≥4）：所有人等比网格
  Widget _buildEvenGrid(int total) {
    final List<String?> all = [null, ...remoteUser]; // null 代表本地（主播）
    final int cols = _bestCols(total);
    final int rows = (total / cols).ceil();

    return Column(
      children: List.generate(rows, (row) {
        final int start = row * cols;
        final int end = min(start + cols, all.length);
        final rowItems = all.sublist(start, end);

        return Expanded(
          child: Row(
            children: rowItems
                .map((uid) => Expanded(
                      child: uid == null
                          ? TRTCCloudVideoView(
                              onViewCreated: (viewId) => _initTRTC(viewId),
                            )
                          : TRTCCloudVideoView(
                              onViewCreated: (viewId) =>
                                  _initRemoteTRTC(viewId, uid),
                            ),
                    ))
                .toList(),
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    trtcCloud.exitRoom();
    super.dispose();
  }
}
