import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';


class FollowView extends GetView<FollowController> {
  const FollowView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SmartRefresher(
        onLoading: controller.onLoading,
        onRefresh: controller.onRefresh,
        controller: controller.refresherController,
        child: ListView.builder(
          itemCount: controller.state.list.length,
          itemBuilder: (BuildContext context, int index) {
            var item = controller.state.list[index];
            return Container(
              padding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              color: Colors.transparent,
              child: Row(
                children: [
                  CircleAvatar(radius: 23, backgroundColor: Colors.grey, backgroundImage: CachedNetworkImageProvider(item['cover_img'])),
                  SizedBox(width: 8),
                  Text(
                    item['name'],
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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

                  Icon(Icons.more_horiz),
                ],
              ),
            );
          },
        ),
      ),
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
}
