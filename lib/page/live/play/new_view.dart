import 'dart:convert';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/state_manager.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/config/app_config.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/service/app_service.dart';
import 'package:live/service/user_service.dart';
import 'package:video_player/video_player.dart';
import 'package:live/page/live/play/controller.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class LivePlayView extends GetView<LivePlayController> {
  LivePlayView({super.key});
  AppService appService = Get.find();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        controller.exitLive();
      },
      child: KeyboardDismissOnTap(
        child: Scaffold(
          backgroundColor: Color(0xff111123),
          body: Stack(
            children: [
              GetBuilder<LivePlayController>(
                id: 'live_player_play_mode',
                builder: (context) {
                  if (controller.state.live_status == 103 ||
                      !controller.isMic.value) {
                    return _buildLivePlayer();
                  }
                  return __buildLivePlayerback();
                },
              ),
              //

              //顶部主播信息和观看人数信息
              Positioned(top: 0, left: 0, right: 0, child: _buildTop()),
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: _buildLinkMicIng(),
              ),

              ///福袋展示
              Positioned(top: 80, left: 16, right: 0, child: _buildLuckyBag()),

              ///客户消息列表信息
              Positioned(bottom: 100, left: 0, child: _buildMessageList()),
              Positioned(top: 100, left: 16, child: _buildBeauty()),

              ///连麦申请提示
              Positioned(
                top: 120,
                left: 0,
                right: 0,
                child: _buildLinkMicApply(),
              ),

              ///热销商品展示
              Positioned(bottom: 80, right: 16, child: _buildHotGoods()),

              ///消息发送和底部操作栏
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: GetBuilder<LivePlayController>(
                  builder: (context) {
                    if (controller.state.sending) {
                      return _buildSend();
                    }
                    return _buildBottom();
                  },
                ),
              ),
              //礼物展示
              Positioned(
                bottom: 100,
                left: 0,
                right: 0,
                child: GetBuilder<LivePlayController>(
                  id: 'gift_animation',
                  builder: (controller) {
                    // 如果没有正在播放的礼物或 URL 为空，不显示
                    if (!controller.state.isPlayingGift) {
                      return const SizedBox.shrink();
                    }
                    return GiftAnimation(
                      key: UniqueKey(),
                      url: controller.state.currentGiftUrl!,
                      onComplete: () {
                        controller.giftComlete();
                      },
                    );
                  },
                ),
              ),
              Positioned.fill(
                child: Obx(() {
                  if (!controller.isPermissionIng.value) {
                    return SizedBox.shrink();
                  }
                  return GlassContainer(
                    height: Get.height,
                    width: Get.width,
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(0),
                    borderColor: Colors.transparent,
                    borderWidth: 0,
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ///构建直播
  Widget _buildLivePlayer() {
    return GetBuilder<LivePlayController>(
      builder: (controller) {
        if (controller.state.playingError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('主播未开播或直播已结束', style: TextStyle(color: Colors.white)),
                //刷新
                OutlinedButton(
                  onPressed: () => controller.rePlay(),
                  child: Text('刷新'),
                ),
              ],
            ),
          );
        }
        if (controller.videoController == null ||
            !controller.videoController!.value.isInitialized) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 10),
                Text('正在加载直播画面...', style: TextStyle(color: Colors.white)),
              ],
            ),
          );
        }
        //获取视频的宽高
        final Size size = controller.videoController!.value.size;
        final double width = size.width;
        final double height = size.height;
        return Center(
          child: AspectRatio(
            aspectRatio: width / height,
            child: VideoPlayer(controller.videoController!),
          ),
        );
      },
    );
  }

  ///构建连麦申请提示
  Widget _buildLinkMicApply() {
    var userService = Get.find<UserService>();
    return GetBuilder<LivePlayController>(
      builder: (controller) {
        if (controller.state.isApplyingLinkMic) {
          return SafeArea(
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                width: 130,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Builder(
                    builder: (context) {
                      if (!controller.isAnchor.value &&
                          controller.state.linkMicUserList.contains(
                            userService.user.value.uid?.toString() ?? '',
                          )) {
                        return Text(
                          '正在连麦中...',
                          style: TextStyle(color: Colors.white),
                        );
                      }
                      return Text(
                        '申请连麦中...',
                        style: TextStyle(color: Colors.white),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        }
        return SizedBox.shrink();
      },
    );
  }

  Widget _buildLinkMicIng() {
    return Obx(() {
      if (controller.state.channelProfile.value == "communication" &&
          !controller.isAnchor.value) {
        return SafeArea(
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              width: 130,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Builder(
                  builder: (context) {
                    return Text(
                      '正在连麦中...',
                      style: TextStyle(color: Colors.white),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      }
      return SizedBox.shrink();
    });
  }

  Future<void> _ensureCameraAndMicPermission() async {
    await controller.checkPermission();
  }

  ///构建直播
  Widget __buildLivePlayerback() {
    return GetBuilder<LivePlayController>(
      id: 'live_player_webview',
      builder: (controller) {
        if (controller.urlRequest == null) {
          return SizedBox.shrink();
        }
        return FutureBuilder(
          future: _ensureCameraAndMicPermission(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: Text('请求权限中...'));
            }
            return Stack(
              children: [
                InAppWebView(
                  initialUrlRequest: controller.urlRequest,
                  // Android WebRTC 权限桥接：必须实现，否则页面里请求相机/麦克风会被默认拒绝或黑屏
                  // 通用权限请求（支持 Android 和 iOS）
                  onPermissionRequest: (controller, request) async {
                    // 自动授予所有权限 同意请求，包括相机和麦克风
                    return PermissionResponse(
                      resources: request.resources,
                      action: PermissionResponseAction.GRANT,
                    );
                  },
                  initialSettings: InAppWebViewSettings(
                    javaScriptEnabled: true,
                    mediaPlaybackRequiresUserGesture: false,
                    allowsInlineMediaPlayback: true,
                    // 允许跨域请求
                    allowsLinkPreview: true,
                    // Android 特定设置：允许混合内容（HTTP/HTTPS）
                    mixedContentMode:
                        MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
                    // 允许 JavaScript 访问其他域
                    javaScriptCanOpenWindowsAutomatically: true, 
                    // 允许不安全的内容
                    useHybridComposition: true,
                    // 允许全屏
                    allowBackgroundAudioPlaying: true, 
                    //声音
                  ),
                  onLoadStop: (webViewController, url) {
                    controller.initWebViewController(webViewController);
                  },

                  onWebViewCreated: (webViewController) {
                    webViewController.addJavaScriptHandler(
                      handlerName: "getRemoteUserList",
                      callback: (args) {
                        controller.setRemoteUserList(args[0]);
                      },
                    );

                    webViewController.addJavaScriptHandler(
                      handlerName: 'getCameraList',
                      callback: (arguments) {
                        controller.setCameraList(arguments[0]);
                      },
                    );
                    webViewController.addJavaScriptHandler(
                      handlerName: 'initComplete',
                      callback: (arguments) {
                        controller.initComplete();
                      },
                    );

                    webViewController.addJavaScriptHandler(
                      handlerName: 'upMicUser',
                      callback: (arguments) {
                        controller.upMicUser(arguments[0]);
                      },
                    );

                    webViewController.addJavaScriptHandler(
                      handlerName: 'downMicUser',
                      callback: (arguments) {
                        controller.upMicUser(arguments[0]);
                      },
                    );
                  },

                  onConsoleMessage: (controller, consoleMessage) {
                    // 输出 console.log 日志到 flutter 控制台（原生方式）
                    print(
                      '[WebView Console ${consoleMessage.messageLevel}]: ${consoleMessage.message}',
                    );
                  },
                  onReceivedServerTrustAuthRequest:
                      (controller, challenge) async {
                        final protectionSpace = challenge.protectionSpace;
                        final host = protectionSpace.host;
                        final sslError = protectionSpace.sslError;
                        final sslCertificate = protectionSpace.sslCertificate;

                        // 记录 SSL 证书验证请求
                        print(
                          '[SSL] 证书验证请求: host=$host, '
                          'protocol=${protectionSpace.protocol}, '
                          'port=${protectionSpace.port}, '
                          'sslErrorCode=${sslError?.code}, '
                          'sslErrorMessage=${sslError?.message}, '
                          'hasCertificate=${sslCertificate != null}',
                        );
                        print('[SSL] 明确接受证书并继续连接: $host');
                        return ServerTrustAuthResponse(
                          action: ServerTrustAuthResponseAction.PROCEED,
                        );
                      },
                ),
                Positioned.fill(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: GetBuilder<LivePlayController>(
                    id: 'live_player_end',
                    builder: (context) {
                      if (controller.state.remoteUserList.contains(
                            controller.state.anchor_id.toString(),
                          ) ||
                          controller.isAnchor.value) {
                        return SizedBox.shrink();
                      }
                      return Container(
                        height: Get.height,
                        width: Get.width,
                        color: Colors.black12,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '主播正在赶来的路上..',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  ///构建福袋
  Widget _buildLuckyBag() {
    return SafeArea(
      child: GetBuilder<LivePlayController>(
        id: 'live_player_lucky_bag',
        builder: (controller) {
          return SizedBox(
            height: 38,
            width: Get.width,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.state.luckyBag.values.toList().length,
                    itemBuilder: (context, index) {
                      var item = controller.state.luckyBag.values
                          .toList()[index];
                      return GestureDetector(
                        onTap: () => controller.showLuckBagDialog(item['id']),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Assets.images.live.fudai.image(
                            width: 38,
                            height: 38,
                          ),
                        ),
                      );
                    },
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.state.redBag.values.toList().length,
                    itemBuilder: (context, index) {
                      var item = controller.state.redBag.values.toList()[index];
                      return GestureDetector(
                        onTap: () => controller.showRebBag(item['id'], item['title']),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Assets.images.live.hongbao.image(
                            width: 38,
                            height: 38,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// 构建消息列表
  Widget _buildMessageList() {
    return GetBuilder<LivePlayController>(
      builder: (controller) {
        return Container(
          height: 200,
          width: 200,
          padding: EdgeInsets.only(left: 10),
          child: ListView.builder(
            controller: controller.scrollController,
            itemCount: controller.state.recentMessages.length,
            itemBuilder: (context, index) {
              try {
                var item = controller.state.recentMessages[index];
                var data = item['data'];
                var type = item['type'];
                var senderJsonStr = item['sender']['userExtension'];
                var sender = jsonDecode(senderJsonStr);

                /// 礼物消息
                if (type == 999) {
                  var giftData = jsonDecode(data);
                  return Container(
                    margin: EdgeInsets.symmetric(vertical: 2),
                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Color.fromRGBO(0, 0, 0, 0.36),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        "${sender['username']}送了${giftData['title']}",
                                    style: TextStyle(
                                      color: Color(0xff8DE9FF),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              maxLines: null,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                /// 系统消息
                else if (type == 998 || type == 997) {
                  return Container(
                    margin: EdgeInsets.symmetric(vertical: 2),
                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          fit: FlexFit.loose,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Color.fromRGBO(0, 0, 0, 0.36),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  ...(() {
                                    switch (type) {
                                      case 998:
                                        return [
                                          TextSpan(
                                            text: "邀请${sender['username']}上麦",
                                            style: TextStyle(
                                              color: Color(0xff8DE9FF),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ];
                                      case 997:
                                        return [
                                          TextSpan(
                                            text: "${sender['username']}同意上麦",
                                            style: TextStyle(
                                              color: Color(0xff8DE9FF),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ];
                                      default:
                                        return [TextSpan(text: "")];
                                    }
                                  })(),
                                ],
                              ),
                              maxLines: null,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                } else if (type == 888) {
                  /// 普通消息
                  return GestureDetector(
                    onTap: ()=>controller.muteUser(item,sender['username']),
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 2),
                      padding: EdgeInsets.symmetric(horizontal: 0, vertical: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Flexible(
                            fit: FlexFit.loose,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Color.fromRGBO(0, 0, 0, 0.36),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: "${sender['username']}：",
                                      style: TextStyle(
                                        color: Color(0xff8DE9FF),
                                        fontSize: 12,
                                      ),
                                    ),
                                    TextSpan(
                                      text: "$data",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                maxLines: null,
                                overflow: TextOverflow.visible,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  return SizedBox.shrink();
                }
              } catch (e) {
                return SizedBox.shrink();
              }
            },
          ),
        );
      },
    );
  }

  Widget _buildSend() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      width: Get.width,
      height: 80,
      decoration: BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.messageController,
              onEditingComplete: () {
                controller.sendMessage(controller.messageController.text);
              },
              focusNode: controller.focusNode,
              decoration: InputDecoration(hintText: "说点什么..."),
            ),
          ),
          IconButton(
            onPressed: () {
              controller.sendMessage(controller.messageController.text);
            },
            icon: Icon(Icons.send),
          ),
        ],
      ),
    );
  }

  Widget _buildBottom() {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16),
        width: Get.width,
        height: 80,
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => controller.showSend(),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(19),
                    color: Color.fromRGBO(0, 0, 0, 0.36),
                  ),
                  child: Row(
                    children: [
                      Text(
                        "说点什么...",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      Spacer(),
                      Image.asset(
                        Assets.images.live.bq.path,
                        width: 20,
                        height: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            ///显示购物车
            Builder(
              builder: (context) {
                if (controller.isAnchor.value) {
                  return SizedBox.shrink();
                }
                return GestureDetector(
                  onTap: () => controller.showGoods(),
                  child: Row(
                    children: [
                      SizedBox(width: 10),
                      Image.asset(
                        Assets.images.live.cart.path,
                        width: 38,
                        height: 38,
                      ),
                    ],
                  ),
                );
              },
            ),

            Builder(
              builder: (context) {
                if (controller.isAnchor.value) {
                  return SizedBox.shrink();
                }
                return Row(
                  children: [
                    SizedBox(width: 10),
                    GestureDetector(
                      child: Image.asset(
                        Assets.images.live.like.path,
                        width: 38,
                        height: 38,
                      ),
                    ),
                  ],
                );
              },
            ),

            ///显示礼物
            Builder(
              builder: (context) {
                if (controller.isAnchor.value) {
                  return SizedBox.shrink();
                }
                return Row(
                  children: [
                    SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => controller.showGift(),
                      child: Image.asset(
                        Assets.images.live.liwu.path,
                        width: 38,
                        height: 38,
                      ),
                    ),
                  ],
                );
              },
            ),

            // /连麦列表按钮
            GestureDetector(
              onTap: () => controller.showLinkMic(),
              child: GetBuilder<LivePlayController>(
                builder: (controller) {
                  if (controller.isAnchor.value) {
                    return Row(
                      children: [
                        SizedBox(width: 10),
                        Assets.images.live.call.image(width: 38, height: 38),
                      ],
                    );
                  }
                  return SizedBox.shrink();
                },
              ),
            ),
            Obx(
              () {
                if(!appService.apply.value){
                  return SizedBox.shrink();
                }
                return GestureDetector(
                  onTap: () => controller.toReport(),
                  child: Row(
                    children: [
                      SizedBox(width: 10),
                      Assets.images.live.report.image(width: 30, height: 30),
                    ],
                  ),
                );
              }
            ),

            SizedBox(width: 10),
            // Image.asset(Assets.images.live.share.path, width: 38, height: 38),
          ],
        ),
      ),
    );
  }

  Widget _buildTop() {
    return SafeArea(
      child: GetBuilder<LivePlayController>(
        builder: (controller) {
          return Container(
            width: Get.width,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 181,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(0, 0, 0, 0.36),
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {},
                        child: AspectRatio(
                          aspectRatio: 1 / 1,
                          child: Container(
                            clipBehavior: Clip.hardEdge,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(19),
                            ),
                            child: CachedNetworkImage(
                              errorWidget: (context, url, error) =>
                                  Errorimage(),
                              imageUrl: controller.state.avatar ?? "",
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: .center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              controller.state.name ?? "",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            // Text(
                            //   "8.9万本场点赞",
                            //   maxLines: 1,
                            //   overflow: TextOverflow.ellipsis,
                            //   style: TextStyle(
                            //     color: Colors.white,
                            //     fontSize: 12,
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                      Builder(
                        builder: (context) {
                          if (controller.isAnchor.value) {
                            return SizedBox.shrink();
                          }
                          return GestureDetector(
                            onTap: () {
                              controller.followLive();
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFFD258C),
                                    Color(0xFFFE245A),
                                  ],
                                  stops: [0.0, 1.0],
                                  transform: GradientRotation(
                                    (159 / 180) * 3.1415926,
                                  ),
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Builder(
                                builder: (context) {
                                  if (controller.state.isLike == 1) {
                                    return Text(
                                      '取消关注',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  }
                                  return Text(
                                    '关注',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(width: 4),
                    ],
                  ),
                ),
                Spacer(),
                Row(
                  children: [
                    // CircleAvatar(radius: 12, backgroundColor: Colors.grey),
                    // SizedBox(width: 4),
                    // CircleAvatar(radius: 12, backgroundColor: Colors.grey),
                    // SizedBox(width: 4),
                    // CircleAvatar(radius: 12, backgroundColor: Colors.grey),
                    // SizedBox(width: 4),
                    Container(
                      height: 25,
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(0, 0, 0, 0.36),
                        borderRadius: BorderRadius.all(Radius.circular(19)),
                      ),
                      child: Center(
                        child: GetBuilder<LivePlayController>(
                          id: 'live_player_person_num',
                          builder: (controller) {
                            return Text(
                              '${controller.state.personNum}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                //退出
                GestureDetector(
                  onTap: () {
                    controller.exitLive();
                  },
                  child: Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// 当前直播间热销商品
  _buildHotGoods() {
    return GetBuilder<LivePlayController>(
      id: 'live_player_hot_goods',
      builder: (controller) {
        var hotGoods = controller.state.hotGoods;
        if (hotGoods.isEmpty) {
          return SizedBox.shrink();
        }
        var storeInfo = hotGoods['storeInfo'];
        return Stack(
          children: [
            SafeArea(
              top: false,
              child: Container(
                width: 135,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    CachedNetworkImage(
                      imageUrl: storeInfo['image'] ?? "",
                      errorWidget: (context, url, error) => Errorimage(),
                      fit: BoxFit.fitWidth,
                    ),
                    SizedBox(height: 10),
                    Text(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      storeInfo['store_name'] ?? "",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: GestureDetector(
                        onTap: () {
                          controller.toDetail(storeInfo['id']);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xfffc5b08),
                            borderRadius: BorderRadius.circular(33),
                          ),
                          child: Text(
                            "${storeInfo['price']}元 抢购",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 5,
              right: 5,
              child: GestureDetector(
                onTap: () {
                  controller.state.hotGoods = {};
                  controller.update(['live_player_hot_goods']);
                },
                child: Icon(Icons.close, color: Colors.black),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 美颜
  Widget _buildBeauty() {
    return Obx(() {
      if (controller.state.channelProfile.value != "communication") {
        return SizedBox.shrink();
      }
      return SizedBox(
        width: 80,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () {
                  controller.switchCamera();
                },
                child: Column(
                  children: [
                    SizedBox(height: 10),
                    const Icon(Icons.switch_camera, color: Colors.white),
                    Text('切换相机', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  showBeauty();
                },
                child: Column(
                  children: [
                    SizedBox(height: 10),
                    Icon(Icons.face, color: Colors.white),
                    Text('美颜', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              //退出连麦
              Obx(() {
                if (controller.isAnchor.value) {
                  return SizedBox.shrink();
                }
                return GestureDetector(
                  onTap: () {
                    controller.exitLink();
                  },
                  child: Column(
                    children: [
                      SizedBox(height: 10),
                      Icon(Icons.exit_to_app, color: Colors.white),
                      Text('退出连麦', style: TextStyle(color: Colors.white)),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      );
    });
  }

  void showBeauty() async {
    // 用 StatefulBuilder 做局部重建，避免拖动时整块 BottomSheet 被 GetBuilder 频繁重建导致手势被打断
    double whiteningLevel = controller.state.whiteningLevel;
    double smoothnessLevel = controller.state.smoothnessLevel;

    await Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
          return Container(
            padding: EdgeInsets.all(16),
            width: Get.width,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: SafeArea(
              child: SizedBox(
                width: Get.width,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('美颜'),
                    // 可拖动进度条
                    Row(
                      children: [
                        Text('美白'),
                        Expanded(
                          child: Slider(
                            min: 0.0,
                            max: 1.0,
                            divisions: 100,
                            value: whiteningLevel.clamp(0.0, 1.0),
                            onChanged: (value) {
                              setState(() {
                                whiteningLevel = value;
                                controller.state.whiteningLevel = value;
                              });
                            },
                            onChangeEnd: (value) {
                              controller.setBeauty();
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text('磨皮'),
                        Expanded(
                          child: Slider(
                            min: 0.0,
                            max: 1.0,
                            divisions: 100,
                            value: smoothnessLevel.clamp(0.0, 1.0),
                            onChanged: (value) {
                              setState(() {
                                smoothnessLevel = value;
                                controller.state.smoothnessLevel = value;
                              });
                            },
                            onChangeEnd: (value) {
                              controller.setBeauty();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class GiftAnimation extends StatefulWidget {
  const GiftAnimation({super.key, this.onComplete, this.url = ""});
  final Function? onComplete;
  final String url;

  @override
  // ignore: library_private_types_in_public_api
  _GiftAnimationState createState() => _GiftAnimationState();
}

class _GiftAnimationState extends State<GiftAnimation>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // 先创建一个临时的 duration，稍后会在 onLoaded 中更新
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3), // 临时 duration
    );

    _controller.addListener(() {
      if (_controller.isCompleted) {
        widget.onComplete?.call();
      }
    });
  }

  @override
  void didUpdateWidget(GiftAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 当 URL 改变时，重置 controller 并准备重新播放
    if (oldWidget.url != widget.url && widget.url.isNotEmpty) {
      // 重置 controller 到初始状态
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 使用 url 作为 key，确保 URL 改变时 Lottie widget 会重新创建
    return Lottie.network(
      widget.url,
      controller: _controller,
      repeat: false,
      onLoaded: (composition) {
        // 当 Lottie 文件加载完成后，更新 controller 的 duration
        _controller.duration = composition.duration;
        // 重置并启动动画（确保每次加载都从头开始）
        _controller.reset();
        _controller.forward();
        print("Lottie 动画加载完成，开始播放: ${widget.url}");
      },
      errorBuilder: (context, error, stackTrace) {
        print("Lottie 加载失败: $error, URL: ${widget.url}");
        return const SizedBox.shrink();
      },
    );
  }
}
