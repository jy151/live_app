import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';


class LiveListStartView extends GetView<LiveListStartController> {
  const LiveListStartView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LiveListStartController>(

      builder: (controller) {
        return Container(
          height: Get.height * 0.7,
          width: Get.width,
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('选择直播场次', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              SizedBox(height: 12),
              Expanded(
                child: SmartRefresher(
                  controller: controller.refreshController,
                  onLoading: () => controller.onLoading(),
                  enablePullDown: false,
                  enablePullUp: true,
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: 179 / 264,
                    ),
                    padding: EdgeInsets.zero,
                    itemCount: controller.state.liveAnchorList.length,
                    itemBuilder: (context, index) {
                      return _buildLiveItem(index);
                    }, 
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildLiveItem(int index) {
    var item = controller.state.liveAnchorList[index];
    return GestureDetector(
      onTap: () => controller.toPreview(item),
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
                            Text(item['desc'] ?? '暂无简介'),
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
                      // 直播结束
                      // if (item['live_status'] == 101) {
                      //   return Assets.images.live.liveing.image(
                      //     width: 60,
                      //     height: 20,
                      //   );
                      // }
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
                    Text(item['name'] ?? "暂无名称"),
                    Spacer(),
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
