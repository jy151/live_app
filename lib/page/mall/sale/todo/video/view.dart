import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:live/page/mall/sale/todo/video/controller.dart';

class SaleTodoVideoView extends GetView<SaleTodoVideoController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<SaleTodoVideoController>(
      builder: (controller) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          backgroundColor: Colors.black,
          appBar: _buildAppbar(),
          body: SingleChildScrollView(
            child: Container(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height - 160,
                minWidth: MediaQuery.of(context).size.width,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Builder(
                    builder: (context) {
                      if (controller.videoController == null) {
                        return Center(child: CircularProgressIndicator());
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  _buildAppbar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      title: Text('观看视频', style: TextStyle(color: Colors.white)),
      centerTitle: true,
      elevation: 0,
      leading: IconButton(
        onPressed: () {
          Get.back();
        },
        icon: Icon(Icons.arrow_back),
      ),
    );
  }
}
