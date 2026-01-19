import 'dart:convert';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/state_manager.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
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
              __buildLivePlayerback(),

              //顶部主播信息和观看人数信息
              Positioned(top: 0, left: 0, right: 0, child: _buildTop()),

              ///福袋展示
              Positioned(top: 80, left: 16, right: 0, child: _buildLuckyBag()),

              ///客户消息列表信息
              Positioned(bottom: 100, left: 0, child: _buildMessageList()),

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
            ],
          ),
        ),
      ),
    );
  }

  ///构建连麦申请提示
  Widget _buildLinkMicApply() {
    var userService = Get.find<UserService>();
    return GetBuilder<LivePlayController>(
      id: 'link_mic_apply',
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
                      if (!controller.isAnchor &&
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

  Future<void> _ensureCameraAndMicPermission() async {
    // Android 和 iOS 都需要运行时权限；否则 WebView 的 getUserMedia 可能黑屏且不触发回调
    // iOS WebView 的 WebRTC 需要原生权限先授予，否则无法推流
    await [Permission.camera, Permission.microphone].request();
  }

  ///构建直播
  Widget __buildLivePlayerback() {
    return GetBuilder<LivePlayController>(
      id: 'live_player_back',
      builder: (controller) {
        // if(controller.state.liveId == null){
        //    return const Center(
        //     child: Column(
        //       mainAxisAlignment: MainAxisAlignment.center,
        //       children: [
        //         CircularProgressIndicator(),
        //         SizedBox(height: 10),
        //         Text('正在加载直播画面...', style: TextStyle(color: Colors.white)),
        //       ],
        //     ),
        //   );
        // }
        // if (controller.state.liveParams.isEmpty) {
        //   return const Center(
        //     child: Column(
        //       mainAxisAlignment: MainAxisAlignment.center,
        //       children: [
        //         CircularProgressIndicator(),
        //         SizedBox(height: 10),
        //         Text('正在加载直播画面...', style: TextStyle(color: Colors.white)),
        //       ],
        //     ),
        //   );
        // }
        return FutureBuilder(
          future: _ensureCameraAndMicPermission(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: Text('请求权限中...'));
            }
            return Stack(
              children: [
                InAppWebView(
                  initialUrlRequest: URLRequest(
                    url: WebUri('https://wangtuomall.com/live/index.html'),
                  ),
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
                    mediaPlaybackRequiresUserGesture: false,
                    allowsInlineMediaPlayback: true,
                  ),
                  onLoadStop: (webViewController, url) {
                    controller.initWebViewController(webViewController);
                  },

                  onWebViewCreated: (webViewController) {
                    // 注册 JavaScript handler 来捕获 console 消息
                    /// 下播
                    webViewController.addJavaScriptHandler(
                      handlerName: 'changeDowncast',
                      callback: (args) {
                        controller.changeDowncast(args);
                      },
                    );

                    /// 添加用户上线事件
                    webViewController.addJavaScriptHandler(
                      handlerName: 'addRemoteUser',
                      callback: (args) {
                        controller.addRemoteUser(args);
                      },
                    );

                    /// 删除用户上线事件
                    webViewController.addJavaScriptHandler(
                      handlerName: 'removeRemoteUser',
                      callback: (args) {
                        controller.removeRemoteUser(args);
                      },
                    );

                    /// 加入连麦用户
                    webViewController.addJavaScriptHandler(
                      handlerName: 'addLinkMicUser',
                      callback: (args) {
                        controller.addLinkMicUser(args);
                      },
                    );

                    /// 删除连麦用户
                    webViewController.addJavaScriptHandler(
                      handlerName: 'removeLinkMicUser',
                      callback: (args) {
                        controller.removeLinkMicUser(args);
                      },
                    );

                    webViewController.addJavaScriptHandler(
                      handlerName: 'connectionStatusChange',
                      callback: (args) {
                        controller.connectionStatusChange(args);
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
                  child: GetBuilder<LivePlayController>(
                    id: 'live_player_status',
                    builder: (controller) {
                      if (controller.state.loading['status'] == 'connecting' ||
                          controller.state.loading['status'] ==
                              'reconnecting') {
                        return Center(
                          child: Column(
                            children: [
                              CupertinoActivityIndicator(),
                              SizedBox(height: 10),
                              Text(controller.state.loading['title'] ?? ''),
                            ],
                          ),
                        );
                      }

                      if (controller.state.loading['status'] ==
                          'disconnected') {
                        return Center(
                          child: Column(
                            children: [
                              Text(controller.state.loading['title'] ?? ''),
                              OutlinedButton(
                                onPressed: () => controller.exitLive(),
                                child: Text('退出'),
                              ),
                            ],
                          ),
                        );
                      }
                      if (controller.state.loading['status'] == 'failed') {
                        return Center(
                          child: Column(
                            children: [
                              Text(controller.state.loading['title'] ?? ''),
                              OutlinedButton(
                                onPressed: () => controller.exitLive(),
                                child: Text('退出'),
                              ),
                            ],
                          ),
                        );
                      }
                      var userService = Get.find<UserService>();

                      var uid = userService.user.value.uid;

                      var anchorId = controller.state.anchor_id;
                      // 主播不在在线用户中
                      var isAnchorOnline = controller.state.linkMicUserList
                          .contains(anchorId.toString());

                      /// 如果当前用户不在连麦用户列表中，并且当前用户不是主播，则显示主播未开播或直播已结束
                      if (((!isAnchorOnline && anchorId != uid) ||
                              (controller.state.watchType == 0 &&
                                  controller.isAnchor)) ||
                          controller.state.anchor_id == 0) {
                        return Container(
                          width: Get.width,
                          height: Get.height,
                          color: Color(0xff111123),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '主播未开播或直播已结束',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return SizedBox.shrink();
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
                      var item = controller.state.luckyBag.values.toList()[index];
                      return GestureDetector(
                        onTap: () => controller.showLuckyBag(item['id']),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Assets.images.live.fudai.image(width: 38, height: 38),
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
                        onTap: () => controller.receiveRedBag(item['id']),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Assets.images.live.hongbao.image(width: 38, height: 38),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }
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
                                            text: "${sender['username']}申请连麦",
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
                if (controller.isAnchor) {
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
                if (controller.isAnchor) {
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
                if (controller.isAnchor) {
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

            ///连麦列表按钮
            SizedBox(width: 10),
            GestureDetector(
              onTap: () => controller.showLinkMic(),
              child: GetBuilder<LivePlayController>(
                builder: (controller) {
                  if (controller.state.isApplyingLinkMic) {
                    return Assets.images.live.calling.image(
                      width: 38,
                      height: 38,
                    );
                  }
                  return Assets.images.live.call.image(width: 38, height: 38);
                },
              ),
            ),

            // SizedBox(width: 10),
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
                      AspectRatio(
                        aspectRatio: 1 / 1,
                        child: Container(
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: CachedNetworkImage(
                            errorWidget: (context, url, error) => Errorimage(),
                            imageUrl: controller.state.avatar ?? "",
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(width: 4),
                      Expanded(
                        child: Column(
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
                            Text(
                              "8.9万本场点赞",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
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
                              colors: [Color(0xFFFD258C), Color(0xFFFE245A)],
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
                          id: 'live_player_num',
                          builder: (controller) {
                            return Text(
                              '${controller.state.remoteUserList.length}',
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
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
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
