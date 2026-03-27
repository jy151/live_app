import 'dart:convert';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/page/live/play/controller.dart';
import 'package:live/page/live/play/weigets/player_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:live/page/live/play/weigets/live_push_view.dart';
import 'package:live/page/live/play/weigets/voice_chat_view.dart';
import 'package:tencent_cloud_chat_sdk/enum/message_elem_type.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class LivePlayerView extends StatefulWidget {
  LivePlayerView({Key? key}) : super(key: key);

  @override
  _LivePlayerViewState createState() => _LivePlayerViewState();
}

class _LivePlayerViewState extends State<LivePlayerView> {
  var controller = Get.put(LivePlayController());
  var sending = false.obs;
  late TextEditingController messageController;
  late FocusNode focusNode;
  late ScrollController _scrollController;

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        /// 延迟滚动
        Future.delayed(Duration(milliseconds: 2000), () {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    messageController = TextEditingController();
    focusNode = FocusNode();
    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        sending.value = true;
      } else {
        sending.value = false;
      }
    });
    ever(controller.messageList, (_) => _scrollToBottom());
  }

  @override
  void dispose() {
    messageController.dispose();
    focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LivePlayController>(
      builder: (controller) {
        return KeyboardDismissOnTap(
          dismissOnCapturedTaps: true,
          child: Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              children: [
                FutureBuilder(
                  future: controller.getRoomInfo(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      return Obx(() {
                        if (!controller.isLiveing.value &&
                            !controller.isAnchor.value) {
                          return PlayerView(
                            url: controller.rtmp,
                            playerController: controller.playerViewController,
                          );
                        }
                        return LivePushView(
                          isReady: controller.isReady.value,
                          role: controller.isAnchor.value
                              ? "anchor"
                              : "audience",
                          url: controller.streaming_url,
                          onReady: (isReady) {
                            controller.isReady.value = isReady;
                          },
                        );
                        // return Obx(
                        //   () => VoiceChatView(
                        //     role: controller.isAnchor.value
                        //         ? "anchor"
                        //         : "audience",
                        //     streaming_url: controller.streaming_url,
                        //     roomId: controller.liveId.toString(),
                        //     isAnchor: controller.isAnchor.value,
                        //     isReady: controller.isReady.value,
                        //     onRemoteUser: (list) {
                        //       controller.setRemoteUser(list);
                        //     },
                        //     onReady: (isReady) {
                        //       controller.isReady.value = isReady;
                        //     },
                        //   ),
                        // );
                      });
                    }
                    return Center(child: CircularProgressIndicator());
                  },
                ),

                /// 顶部
                Positioned(top: 0, left: 0, right: 0, child: _buildTop()),

                /// 退出连麦按钮
                Positioned(top: 100, left: 0, right: 0, child: _buildMicro()),
                Positioned(top: 80, left: 16, right: 0, child: _buildBenefit()),

                /// 消息列表
                Positioned(
                  bottom: 70,
                  left: 0,
                  child: Obx(() {
                    if (!controller.isReady.value &&
                        controller.isAnchor.value) {
                      return SizedBox.shrink();
                    }
                    return _messageList();
                  }),
                ),

                ///热销商品展示
                Positioned(bottom: 80, right: 16, child: _buildHotGoods()),

                /// 礼物动画
                Positioned(
                  bottom: 100,
                  left: 0,
                  right: 0,
                  child: GetBuilder<LivePlayController>(
                    id: 'gift_animation',
                    builder: (controller) {
                      // 如果没有正在播放的礼物或 URL 为空，不显示
                      if (!controller.isPlayingGift.value) {
                        return const SizedBox.shrink();
                      }
                      return GiftAnimation(
                        key: UniqueKey(),
                        url: controller.currentGiftUrl.value!,
                        onComplete: () {
                          controller.giftComlete();
                        },
                      );
                    },
                  ),
                ),

                /// 发送信息底部控制栏
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Obx(() {
                    if (!controller.isReady.value &&
                        controller.isAnchor.value) {
                      return SizedBox.shrink();
                    }
                    return Obx(() {
                      return sending.value ? _buildSend() : _buildBottom();
                    });
                  }),
                ),

                ///热销商品展示
                Positioned(
                  bottom: 80,
                  right: 16,
                  child: Obx(() {
                    if (controller.isReady.value && controller.isAnchor.value) {
                      return _buildHotGoods();
                    }
                    return SizedBox.shrink();
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _messageList() {
    return SafeArea(
      child: Container(
        width: 200,
        height: 200,
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Obx(() {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          });
          return ListView.builder(
            controller: _scrollController,
            itemCount: controller.messageList.length,
            itemBuilder: (context, index) {
              var message = controller.messageList[index];
              var nickname = message.nickName.isBlank ?? false
                  ? "暂无名称: "
                  : "${message.nickName!} ";
              var userId =  message.sender;
              if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_TEXT) {
                return GestureDetector(
                  onTap: () {
                    //禁言
                    controller.muteUser(userId);
                  },
                  child: Text.rich(
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    TextSpan(
                      children: [
                        TextSpan(
                          text: nickname,
                          style: TextStyle(color: Colors.blueAccent),
                        ),
                        TextSpan(
                          text: message.textElem?.text ?? "",
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_CUSTOM) {
                try {
                  var messageData = json.decode(message.customElem?.data ?? '');
                  if (messageData['type'] == 'gift') {
                    var data = json.decode(messageData['data']);
                    return Text.rich(
                      TextSpan(
                        style: TextStyle(
                          color: Colors.blueAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          TextSpan(text: nickname),
                          TextSpan(text: "送出了${data['title']}"),
                        ],
                      ),
                    );
                  }
                } catch (e) {
                  return SizedBox.shrink();
                }
              }
              return SizedBox.shrink();
            },
          );
        }),
      ),
    );
  }

  /// 发送信息输入框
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
              controller: messageController,
              onEditingComplete: () {},
              focusNode: focusNode,
              decoration: InputDecoration(hintText: "说点什么..."),
            ),
          ),
          IconButton(
            onPressed: () async {
              await controller.sendMessage(messageController.text);
              messageController.clear();
              focusNode.unfocus();
            },
            icon: Icon(Icons.send),
          ),
        ],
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
                            child: Obx(
                              () => CachedNetworkImage(
                                errorWidget: (context, url, error) =>
                                    Errorimage(),
                                imageUrl: controller.cover_img.value,
                                fit: BoxFit.cover,
                              ),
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
                            Obx(
                              () => Text(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                controller.name.value,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Obx(
                        () => controller.isAnchor.value
                            ? SizedBox.shrink()
                            : GestureDetector(
                                onTap: () => controller.followLive(),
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
                                  child: Obx(() {
                                    if (controller.is_like.value == 1) {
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
                                  }),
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
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        height: 25,
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Color.fromRGBO(0, 0, 0, 0.36),
                          borderRadius: BorderRadius.all(Radius.circular(19)),
                        ),
                        child: Obx(() {
                          return Center(
                            child: Text(
                              '${controller.personNum.value}人',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
                //退出
                GestureDetector(
                  onTap: () {
                    Get.back();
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

  Widget _buildBottom() {
    return GetBuilder<LivePlayController>(
      builder: (controller) {
        return SafeArea(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16),
            width: Get.width,
            height: 80,
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      sending.value = true;
                      focusNode.requestFocus();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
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
                  onTap: () {
                    controller.showUserList();
                  },
                  child: GetBuilder<LivePlayController>(
                    builder: (controller) {
                      if (controller.isAnchor.value) {
                        return Row(
                          children: [
                            SizedBox(width: 10),
                            Assets.images.live.userList.image(
                              width: 38,
                              height: 38,
                            ),
                          ],
                        );
                      }
                      return SizedBox.shrink();
                    },
                  ),
                ),
                Obx(() {
                  if (controller.isAnchor.value) {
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
                }),

                SizedBox(width: 10),
                // Image.asset(Assets.images.live.share.path, width: 38, height: 38),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 当前直播间热销商品
  Widget _buildHotGoods() {
    return Obx(() {
      var hotGoods = controller.hotGoods;
      if (hotGoods.isEmpty) {
        return SizedBox.shrink();
      }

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
                    imageUrl: hotGoods['cover_img'] ?? "",
                    errorWidget: (context, url, error) => Errorimage(),
                    fit: BoxFit.fitWidth,
                  ),
                  SizedBox(height: 10),
                  Text(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    hotGoods['name'] ?? "",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: GestureDetector(
                      onTap: () {
                        controller.toDetail(hotGoods['product_id']);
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
                          "${hotGoods['price']}元 抢购",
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
                controller.hotGoods.value = {};
              },
              child: Icon(Icons.close, color: Colors.black),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildBenefit() {
    return SafeArea(
      child: Row(
        children: [
          Obx(() {
            if (controller.redBag.containsKey("id")) {
              return GestureDetector(
                onTap: () => controller.showRebBag(
                  controller.redBag['id'],
                  controller.redBag['title'],
                ),
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Assets.images.live.hongbao.image(
                    width: 38,
                    height: 38,
                  ),
                ),
              );
            }
            return SizedBox.shrink();
          }),
          SizedBox(width: 16),
          Obx(() {
            if (controller.fudai.containsKey("id")) {
              return GestureDetector(
                onTap: () =>
                    controller.showLuckBagDialog(controller.fudai['id']),
                child: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Assets.images.live.fudai.image(width: 38, height: 38),
                ),
              );
            }
            return SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  Widget _buildMicro() {
    return Obx(() {
      if (controller.isLiveing.value && !controller.isAnchor.value) {
        return GestureDetector(
          onTap: () {
            controller.exitMicro();
          },
          child: Center(
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Color.fromRGBO(0, 0, 0, 0.36),
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("点击退出连麦", style: TextStyle(color: Colors.white)),
                      Icon(Icons.close, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      } else {
        return SizedBox.shrink();
      }
    });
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
