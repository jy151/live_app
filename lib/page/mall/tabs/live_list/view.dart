import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/search_input.dart';
import 'package:live/service/user_service.dart';
import 'package:live/wigets/category_list.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:live/wigets/category_tag_list.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/mall/tabs/live_list/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class LiveListView extends GetView<LiveListController> {
  LiveListView({super.key});
  @override
  final LiveListController controller = Get.put(LiveListController());

  UserService userService = Get.find<UserService>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: GetBuilder<LiveListController>(
        builder: (controller) {
          if (userService.user.value.is_anchor == 1) {
            return GestureDetector(
              onTap: () => controller.toLiveStart(),
              child: Assets.images.live.liveStart.image(width: 48, height: 67),
            );
          } else {
            return SizedBox.shrink();
          }
        },
      ),
      backgroundColor: fromCssColor("#F8F7F5"),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: SafeArea(child: SearchInput(hintText: "请输入商品名称",onSubmitted: (value) {
                    controller.state.keyword = value;
                    controller.onRefresh();
                  },),
           
                  ),
                ),
                const SizedBox(height: 12),
                GetBuilder<LiveListController>(
                  builder: (context) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => controller.changeStatus(100),
                          child: CategoryItem(
                            select: controller.state.status == 100,
                            label: "全部直播",
                          ),
                        ),
                        GestureDetector(
                          onTap: () => controller.changeStatus(101),
                          child: CategoryItem(
                            select: controller.state.status == 101,
                            label: "正在直播",
                          ),
                        ),
                        GestureDetector(
                          onTap: () => controller.changeStatus(102),
                          child: CategoryItem(
                            select: controller.state.status == 102,
                            label: "即将开播",
                          ),
                        ),
                        GestureDetector(
                          onTap: () => controller.changeStatus(103),
                          child: CategoryItem(
                            select: controller.state.status == 103,
                            label: "直播回放",
                          ),
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 25,
                        child: GetBuilder<LiveListController>(
                          builder: (context) {
                            return ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: controller.state.liveClassList.length,
                              itemBuilder: (context, index) => GestureDetector(
                                onTap: () => controller.changeLiveClass(index),
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: CategoryTagItem(
                                    label: controller
                                        .state
                                        .liveClassList[index]['name'],
                                    select:
                                        controller.state.liveClassId ==
                                        controller
                                            .state
                                            .liveClassList[index]['id'],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Text("筛选", style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Expanded(
            child: GetBuilder<LiveListController>(
              builder: (context) {
                return SmartRefresher(
                  controller: controller.refreshController,
                  onRefresh: () => controller.onRefresh(),
                  onLoading: () => controller.onLoading(),
                  child: GridView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    itemCount: controller.state.liveList.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: 179 / 264,
                    ),
                    itemBuilder: (context, index) => _buildLiveItem(index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveItem(int index) {
    var item = controller.state.liveList[index];
    return GestureDetector(
      onTap: () => controller.toLivePlay(item),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 179 / 233,
                  child: Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: item['cover_img'],
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      width: double.infinity,
                      height: 43,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(8),
                          bottomRight: Radius.circular(8),
                        ),
                        color: Color.fromRGBO(0, 0, 0, 0.56),
                      ),
                      child: DefaultTextStyle(
                        style: TextStyle(color: Colors.white, fontSize: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['desc'] ?? '暂无简介',maxLines: 1,overflow: TextOverflow.ellipsis,),
                            // Spacer(),
                            // Text("满200减80"),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Builder(
                    builder: (context) {
                      if (item['live_status'] == 101) {
                        return Assets.images.live.liveing.image(
                          width: 60,
                          height: 20,
                        );
                      } else if (item['live_status'] == 102) {
                        return Assets.images.live.jjzb.image(
                          width: 76,
                          height: 20,
                        );
                      } else if (item['live_status'] == 103) {
                        return Assets.images.live.hf.image(
                          width: 75,
                          height: 20,
                        );
                      } else {
                        return SizedBox.shrink();
                      }
                    },
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar( 
                      backgroundImage: CachedNetworkImageProvider(
                        item['anchor_img'] ?? "",
                      ),
                      radius: 12,
                    ),
                    SizedBox(width: 4),
                    Expanded(child: Text(item['name'] ?? "暂无名称",maxLines: 1,overflow: TextOverflow.ellipsis,)),
                    Image.asset(
                      Assets.images.common.hot.path,
                      width: 16,
                      height: 16,
                    ),
                    Text( 
                      item['heat']?.toString() ?? '0',
                      style: TextStyle(fontSize: 12),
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
