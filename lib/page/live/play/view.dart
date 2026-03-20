import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/page/live/play/controller.dart';
import 'package:live/page/live/play/weigets/player_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
                          return PlayerView(url: controller.rtmp);
                        }
                        return VoiceChatView(
                          streaming_url: controller.streaming_url,
                          roomId: controller.liveId.toString(),
                          isAnchor: controller.isAnchor.value,
                        );
                      });
                    }
                    return Center(child: CircularProgressIndicator());
                  },
                ),
                Positioned(top: 0, left: 0, right: 0, child: _buildTop()),
                Positioned(bottom: 70, left: 0, child: _messageList()),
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
                    return sending.value ? _buildSend() : _buildBottom();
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
              if (message.elemType == MessageElemType.V2TIM_ELEM_TYPE_TEXT) {
                return Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: message.nickName.isBlank ?? false
                            ? "暂无名称: "
                            : "${message.nickName!} ",
                        style: TextStyle(
                          color: Colors.blue,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: message.textElem?.text ?? "",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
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
                                imageUrl: controller.cover_img.value ?? "",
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
                      GestureDetector(
                        onTap: () => controller.followLive(),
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
                      SizedBox(width: 4),
                    ],
                  ),
                ),
                Spacer(),
                Row(
                  children: [
                    Container(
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
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        );
                      }),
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
                  onTap: () {},
                  child: GetBuilder<LivePlayController>(
                    builder: (controller) {
                      if (controller.isAnchor.value) {
                        return Row(
                          children: [
                            SizedBox(width: 10),
                            Assets.images.live.call.image(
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
                  if (!controller.isAnchor.value) {
                    return SizedBox.shrink();
                  }
                  return GestureDetector(
                    onTap: () {},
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

