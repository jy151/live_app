import 'dart:convert';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get/state_manager.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:video_player/video_player.dart';
import 'package:live/page/live/play/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class LivePlayView extends GetView<LivePlayController> {
  LivePlayView({super.key});

  @override
  Widget build(BuildContext context) {
    return KeyboardDismissOnTap(
      child: Scaffold(
        backgroundColor: Color(0xff111123),
        body: Stack(
          children: [
            GetBuilder<LivePlayController>(
              builder: (controller) {
                if (controller.state.playingError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '主播未开播或直播已结束',
                          style: TextStyle(color: Colors.white),
                        ),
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
                        Text(
                          '正在加载直播画面...',
                          style: TextStyle(color: Colors.white),
                        ),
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
            ),
            Positioned(top: 0, left: 0, right: 0, child: _buildTop()),
            Positioned(bottom: 70, left: 0, child: _buildMessageList()),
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
          ],
        ),
      ),
    );
  }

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
                var senderJsonStr = item['sender']['userExtension'];
                var sender = jsonDecode(senderJsonStr);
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
                                  text: "${data}",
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
            SizedBox(width: 10),
            Image.asset(Assets.images.live.cart.path, width: 38, height: 38),
            SizedBox(width: 10),
            Image.asset(Assets.images.live.like.path, width: 38, height: 38),
            SizedBox(width: 10),
            Image.asset(Assets.images.live.liwu.path, width: 38, height: 38),
            SizedBox(width: 10),
            Image.asset(Assets.images.live.share.path, width: 38, height: 38),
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
                          // 添加关注逻辑
                        },
                        child: Container(
                          width: 50,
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
                          child: Text(
                            '关注',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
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
                    CircleAvatar(radius: 12, backgroundColor: Colors.grey),
                    SizedBox(width: 4),
                    CircleAvatar(radius: 12, backgroundColor: Colors.grey),
                    SizedBox(width: 4),
                    CircleAvatar(radius: 12, backgroundColor: Colors.grey),
                    SizedBox(width: 4),
                    Container(
                      height: 25,
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(0, 0, 0, 0.36),
                        borderRadius: BorderRadius.all(Radius.circular(19)),
                      ),
                      child: Center(
                        child: Obx(
                          () => Text(
                            '${controller.live.num_people.value}',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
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
}
