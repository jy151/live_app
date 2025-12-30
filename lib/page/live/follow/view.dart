import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FollowView extends GetView<FollowController> {
  const FollowView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<FollowController>(
      builder: (context) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: _buildAppBar(),
          body: SmartRefresher(
            onLoading: controller.onLoading,
            onRefresh: controller.onRefresh,
            controller: controller.refresherController,
            enablePullDown: true,
            enablePullUp: true,
            child: SingleChildScrollView(
              child: Builder(
                builder: (context) {
                  if (controller.state.list.isEmpty) {
                    return Column(
                      children: [
                        SizedBox(height: 100),
                        Assets.images.live.empty.image(width: 200, height: 200),
                        SizedBox(height: 20),
                        Text(
                          "暂无关注",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: controller.state.list.length,
                    itemBuilder: (BuildContext context, int index) {
                      var item = controller.state.list[index];
                      return Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 16,
                        ),
                        color: Colors.transparent,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 23,
                              backgroundColor: Colors.grey,
                              backgroundImage: CachedNetworkImageProvider(
                                item['cover_img'],
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              item['name'],
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Spacer(),
                            Container(
                              width: 66,
                              height: 30,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: Color(0xffD9D9D9),
                              ),
                              child: Center(
                                child: Text(
                                  "已关注",
                                  style: TextStyle(color: Color(0xff666666)),
                                ),
                              ),
                            ),
                            SizedBox(width: 14),

                            GestureDetector(
                              onTap: () => _showBottomSheet(
                                context,
                                item['name'],
                                item['anchor_id'],
                              ),
                              child: Icon(Icons.more_horiz),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("我的关注", style: TextStyle(color: Colors.black)),
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }

  void _showBottomSheet(BuildContext context, String liveName, int id) {
    showAppBottomSheet(
      context,
      Container(
        height: 247,
        color: fromCssColor("#f3f3f5"),
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        width: Get.width,
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              "${liveName}的直播间",
              style: TextStyle(fontSize: 16, fontWeight: .w600),
            ),

            SizedBox(height: 16),
            GestureDetector(
              onTap: () => controller.unFollowLive(id),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16),
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(
                      "不在关注",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.red,
                        fontWeight: .w600,
                      ),
                    ),

                    Spacer(),
                    Assets.images.live.prohibit.image(width: 24, height: 24),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                width: Get.width,
                padding: EdgeInsets.symmetric(horizontal: 16),
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Text(
                      "在考虑一下",
                      style: TextStyle(fontSize: 16, fontWeight: .w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
