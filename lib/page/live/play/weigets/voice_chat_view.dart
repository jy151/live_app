// import 'dart:async';
// import 'package:get/get.dart';
// import 'package:flutter/material.dart';
// import 'package:live/service/user_service.dart';
// import 'package:tencent_rtc_sdk/trtc_cloud.dart';
// import 'package:tencent_rtc_sdk/trtc_cloud_def.dart';
// import 'package:live/utils/generate_test_user_sig.dart';
// import 'package:tencent_rtc_sdk/trtc_cloud_listener.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:tencent_rtc_sdk/trtc_cloud_video_view.dart';

// class VoiceChatView extends StatefulWidget {
//   String streaming_url;
//   String roomId;
//   bool isAnchor;
//   Function(bool)? onReady;
//   Function(List<String>)? onRemoteUser;
//   String role;
//   bool isReady;
//   VoiceChatView({
//     Key? key,
//     required this.streaming_url,
//     required this.roomId,
//     required this.isAnchor,
//     required this.role,
//     required this.onReady,
//     required this.isReady,
//     required this.onRemoteUser,
//   }) : super(key: key);

//   @override
//   _VoiceChatViewState createState() => _VoiceChatViewState();
// }

// class _VoiceChatViewState extends State<VoiceChatView> {
//   late TRTCCloud trtcCloud;
//   final userService = Get.find<UserService>();

//   get userId => userService.user.value.uid.toString();

//   late String roomId;
//   late String streaming_url;
//   late int localViewId;
//   late bool isAnchor;
//   late String role;

//   /// 远程直播用户ID
//   late TRTCUser selfUser;
//   var remoteUser = <String>[];
//   late TRTCPublishTarget target;
//   late String taskId;
//   late TRTCStreamMixingConfig config;
//   late TRTCStreamEncoderParam param;
//   var frontCamera = true;

//   /// 准备直播
//   var isReady;
//   bool _isCountingDown = false;
//   int _countdownSeconds = 3;
//   Timer? _countdownTimer;

//   @override
//   void initState() {
//     setState(() {
//       isReady = widget.isReady;
//       roomId = widget.roomId;
//       streaming_url = widget.streaming_url;
//       isAnchor = widget.isAnchor;
//       role = widget.role;
//     });

//     super.initState();
//   }

//   Future<void> _initTRTC(int viewId) async {
//     if (GetPlatform.isAndroid &&
//         (!(await Permission.camera.request().isGranted) ||
//             !(await Permission.microphone.request().isGranted))) {
//       return;
//     }
//     trtcCloud = (await TRTCCloud.sharedInstance());

//     TRTCCloudListener listener = TRTCCloudListener(
//       onError: (errCode, errMsg) {
//         print("onError: $errCode, $errMsg");
//       },
//       onStartPublishMediaStream: (taskId, errCode, errMsg, extraInfo) {
//         this.taskId = taskId;
//       },
//       onUserVideoAvailable: (userId, available) {
//         setState(() {
//           if (available) {
//             remoteUser.add(userId);
//             remoteUser = remoteUser.toSet().toList();
//           } else {
//             remoteUser.remove(userId);
//             remoteUser = remoteUser.toSet().toList();
//           }
       
//         });
//            if (isAnchor && role == "anchor") {
//             layoutGenerate(config, param);
//             trtcCloud.updatePublishMediaStream(taskId, target, param, config);
//           }
//           widget.onRemoteUser?.call(remoteUser);
//       },
//     );

//     trtcCloud.registerListener(listener);

//     String userSig = GenerateTestUserSig.genTestSig(userId);
//     trtcCloud.enterRoom(
//       TRTCParams(
//         sdkAppId: GenerateTestUserSig.sdkAppId,
//         userId: userId,
//         userSig: userSig,
//         role: TRTCRoleType.anchor,
//         strRoomId: roomId,
//       ),
//       TRTCAppScene.live,
//     );
//     trtcCloud.setLocalRenderParams(
//       TRTCRenderParams(
//         fillMode: TRTCVideoFillMode.fit,
//         mirrorType: TRTCVideoMirrorType.auto,
//         rotation: TRTCVideoRotation.rotation0,
//       ),
//     );
//     trtcCloud.startLocalPreview(true, viewId);
//     trtcCloud.startLocalAudio(TRTCAudioQuality.speech);
//     if (isReady && role == 'anchor') {
//       startPublish();
//     }
//   }

//   // ─────────────────────────────────────────────────────────────────────────────
//   // CDN 混流布局生成
//   //
//   // 规则（画布 1080×1920）：
//   //   总人数 = 1（仅主播）       → 主播铺满
//   //   总人数 ≥ 2               → 所有人横向等宽平分
//   // ─────────────────────────────────────────────────────────────────────────────
//   void layoutGenerate(
//     TRTCStreamMixingConfig config,
//     TRTCStreamEncoderParam param,
//   ) {
//     const int W = 1080;
//     const int H = 1920;

//     param.videoEncodedWidth = W;
//     param.videoEncodedHeight = H;
//     param.videoEncodedKbps = 5000;
//     param.videoEncodedFPS = 30;
//     param.videoEncodedGOP = 3;
//     param.audioEncodedSampleRate = 48000;
//     param.audioEncodedChannelNum = 2;
//     param.audioEncodedKbps = 128;
//     param.audioEncodedCodecType = 2;

//     config.videoLayoutList = [];

//     final int total = 1 + remoteUser.length; // 主播 + 连麦人数

//     if (total == 1) {
//       // ── 仅主播：铺满 ──────────────────────────────────────────────────────────
//       _addLayout(config, userId, 0, 0, W, H, zOrder: 0);
//     } else {
//       // ── 连麦人数超过1人（总人数≥2）：所有人按 1080×1920 画布等宽平分 ─────────────
//       final List<String> all = _orderedUsers();
//       for (int i = 0; i < all.length; i++) {
//         final int left = (W * i) ~/ all.length;
//         final int right = i == all.length - 1 ? W : (W * (i + 1)) ~/ all.length;
//         _addLayout(config, all[i], left, 0, right, H, zOrder: 0);
//       }
//     }
//   }

//   void _addLayout(
//     TRTCStreamMixingConfig config,
//     String uid,
//     int left,
//     int top,
//     int right,
//     int bottom, {
//     int zOrder = 0,
//   }) {
//     TRTCVideoLayout layout = TRTCVideoLayout();
//     layout.fixedVideoStreamType = TRTCVideoStreamType.big;
//     layout.rect = TRTCRect(top: top, left: left, right: right, bottom: bottom);
//     layout.zOrder = zOrder;
//     layout.fixedVideoUser = TRTCUser(userId: uid, strRoomId: roomId);
//     layout.fillMode = TRTCVideoFillMode.fit;
//     config.videoLayoutList.add(layout);
//   }

//   Future<void> _initRemoteTRTC(int viewId, String userId) async {
//     trtcCloud.startRemoteView(userId, TRTCVideoStreamType.big, viewId);
//   }

//   List<String> _orderedUsers() {
//     final List<String> all = [userId, ...remoteUser];
//     all.sort();
//     return all;
//   }

//   // ─────────────────────────────────────────────────────────────────────────────
//   // UI 布局（与 CDN 混流规则保持一致）
//   // ─────────────────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     final int total = 1 + remoteUser.length;

//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           _buildLayout(context, total),
//           Positioned(
//             bottom: 70,
//             left: 0,
//             right: 0,
//             child: Builder(
//               builder: (context) {
//                 if (!isReady) {
//                   return _buildBottomBar();
//                 } else {
//                   return SizedBox.shrink();
//                 }
//               },
//             ),
//           ),
//           if (_isCountingDown) _buildCountdownOverlay(),

//           // 切换摄像头
//           Positioned(
//             top: 80,
//             right: 20,
//             child: SafeArea(
//               child: TextButton(
//                 onPressed: _switchCamera,
//                 child: Column(
//                   children: [
//                     Icon(Icons.switch_camera,color: Colors.white,),
//                     Text("切换摄像头",style: TextStyle(color: Colors.white,fontSize: 12),),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// 切换摄像头
//   void _switchCamera() {
//     frontCamera = !frontCamera;
//     trtcCloud.getDeviceManager().switchCamera(frontCamera);
//   }

//   Widget _buildLayout(BuildContext context, int total) {
//     // 只在单人时铺满；有人上麦后主播也加入等宽平分布局
//     if (total == 1) {
//       return _buildFullScreen();
//     }
//     return _buildEqualSplitLayout();
//   }

//   /// 1人：主播铺满
//   Widget _buildFullScreen() {
//     return SizedBox.expand(
//       child: TRTCCloudVideoView(onViewCreated: (viewId) => _initTRTC(viewId)),
//     );
//   }

//   /// 2人及以上：所有人横向等宽平分（所有端保持一致顺序）
//   Widget _buildEqualSplitLayout() {
//     final List<String> all = _orderedUsers();

//     return Row(
//       children: all
//           .map(
//             (uid) => Expanded(
//               child: Center(
//                 child: AspectRatio(
//                   aspectRatio: 1080 / 1920,
//                   child: uid == userId
//                       ? TRTCCloudVideoView(
//                           onViewCreated: (viewId) => _initTRTC(viewId),
//                         )
//                       : TRTCCloudVideoView(
//                           onViewCreated: (viewId) =>
//                               _initRemoteTRTC(viewId, uid),
//                         ),
//                 ),
//               ),
//             ),
//           )
//           .toList(),
//     );
//   }

//   ///底部控制
//   Widget _buildBottomBar() {
//     if (role == "anchor") {
//       return SafeArea(
//         child: Container(
//           margin: EdgeInsets.only(bottom: 20),
//           padding: EdgeInsets.symmetric(horizontal: 20),
//           width: Get.width,
//           height: 50,
//           child: Center(
//             child: ElevatedButton(
//               onPressed: _startCountdownThenPublish,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Color(0xfffc5b08),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: Center(
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.live_tv, color: Colors.white),
//                     SizedBox(width: 10),
//                     Text("开始直播", style: TextStyle(color: Colors.white)),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       );
//     } else {
//       return SizedBox.shrink();
//     }
//   }

//   void _startCountdownThenPublish() {
//     if (_isCountingDown || isReady) return;

//     setState(() {
//       _isCountingDown = true;
//       _countdownSeconds = 3;
//     });

//     _countdownTimer?.cancel();
//     _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (!mounted) {
//         timer.cancel();
//         return;
//       }

//       if (_countdownSeconds <= 1) {
//         timer.cancel();
//         setState(() {
//           _isCountingDown = false;
//           _countdownSeconds = 3;
//         });
//         startPublish();
//       } else {
//         setState(() {
//           _countdownSeconds -= 1;
//         });
//       }
//     });
//   }

//   Widget _buildCountdownOverlay() {
//     return Positioned.fill(
//       child: IgnorePointer(
//         child: Container(
//           color: Colors.black.withOpacity(0.45),
//           child: Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   '$_countdownSeconds',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 92,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 const Text(
//                   '即将开始直播',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 18,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   /// 开始推流
//   void startPublish() {
//     if (isAnchor && role == "anchor") {
//       if (isAnchor) {
//         target = TRTCPublishTarget();
//         target.mode = TRTCPublishMode.mixStreamToCdn;
//         TRTCPublishCdnUrl cdnUrlEntity = TRTCPublishCdnUrl();
//         cdnUrlEntity.rtmpUrl = streaming_url;
//         cdnUrlEntity.isInternalLine = true;
//         target.cdnUrlList = [cdnUrlEntity];
//         param = TRTCStreamEncoderParam();
//         config = TRTCStreamMixingConfig();

//         layoutGenerate(config, param);
//         trtcCloud.startPublishMediaStream(target, param, config);
//         setState(() {
//           isReady = true;
//           widget.onReady?.call(isReady);
//         });
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _countdownTimer?.cancel();
//     trtcCloud.exitRoom();
//     super.dispose();
//   }
// }
