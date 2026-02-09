import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/router/app_routers.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:live/wigets/category_tag_list.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:live/page/mall/goods/flash_sale/controller.dart';

class FlashSaleView extends GetView<FlashSaleController> {
  const FlashSaleView({super.key});

  @override
  Widget build(BuildContext context) {
    return ScrollFadeHeaderScaffold(
      title: '限时秒杀',
      backgroundColor: Color(0xfff6f6f6),
      appBarInitialColor: Colors.transparent,
      appBarCollapsedColor: Colors.white,
      leadingInitialColor: Colors.white,
      leadingCollapsedColor: Colors.black,
      titleInitialColor: Colors.white,
      titleCollapsedColor: Colors.black,
      body: SmartRefresher(
        controller: controller.refreshController,
        onRefresh: controller.onRefresh,
        onLoading: controller.onLoading,
        enablePullDown: true,
        enablePullUp: true,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Container(height: 252, color: Colors.red),
              AspectRatio(
                aspectRatio: 375 / 252,
                child: GetBuilder<FlashSaleController>(
                  builder: (controller) {
                    if (controller.state.imgs.isEmpty) {
                      return SizedBox.shrink();
                    }
                    return Swiper(
                      autoplay: true,
                      itemCount: controller.state.imgs.length,
                      itemBuilder: (context, index) {
                        return CachedNetworkImage(
                          fit: BoxFit.fill,
                          imageUrl: controller.state.imgs[index] ?? '',
                          errorWidget: (context, url, error) => Errorimage(),
                        );
                      },
                    );
                  },
                ),
              ),
              Transform.translate(
                offset: Offset(0, -20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xfff6f6f6),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  constraints: BoxConstraints(minHeight: Get.height - 232),
                  child: Column( 
                    children: [
                      // Container(
                      //   clipBehavior: Clip.hardEdge,
                      //   width: Get.width,
                      //   height: 50,
                      //   decoration: BoxDecoration(
                      //     borderRadius: BorderRadius.vertical(
                      //       top: Radius.circular(20),
                      //     ),
                      //     gradient: LinearGradient(
                      //       begin: Alignment.centerLeft,
                      //       end: Alignment.centerRight,
                      //       colors: [Color(0xFFEB5F62), Color(0xFFEC6A84)],
                      //       stops: [0.244, 1.0],
                      //     ),
                      //   ),
                      //   child: GetBuilder<FlashSaleController>(
                      //     builder: (controller) {
                      //       return ListView.builder(
                      //         itemCount: controller.state.seckillTime.length,
                      //         scrollDirection: Axis.horizontal,
                      //         itemBuilder: (context, index) {
                      //           return GestureDetector(
                      //             onTap: () => controller.changeTabIndex(index),

                      //             child: _buildTabItem(
                      //               index,
                      //               isSelected:
                      //                   controller.state.currentTabIndex ==
                      //                   index,
                      //             ),
                      //           );
                      //         },
                      //       );
                      //     },
                      //   ),
                      // ),
                      SizedBox(height: 16),
                      GetBuilder<FlashSaleController>(
                        builder: (controller) {
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: controller.state.list.length,
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () => Get.toNamed(
                                  AppRouters.mall_goods_detail,
                                  arguments: {
                                    'id': controller
                                        .state
                                        .list[index]['product_id'],
                                    'isSeckill': true,
                                    'activityId': controller
                                        .state
                                        .list[index]['activity_id'],
                                    'timeId':
                                        controller.state.list[index]['time_id'],
                                    'seckillId':
                                        controller.state.list[index]['id'],
                                  },
                                ),
                                child: _buildGoodsItem(index),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoodsItem(int index) {
    var item = controller.state.list[index];
    var store_label = item['store_label'] ?? [];
    return Container(
      margin: EdgeInsets.only(bottom: 8, left: 16, right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: item['image'] ?? '',
                errorWidget: (context, url, error) => Errorimage(),
                width: 100,
                height: 100,
              ),
            ),
            SizedBox(width: 5),
            Expanded(
              child: SizedBox(
                height: 115,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'] ?? '',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 5),
                    SizedBox(
                      height: 25,
                      child: ListView.builder(
                        scrollDirection: .horizontal,
                        itemCount: store_label.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: CategoryTagItem(
                              label: store_label[index]['label_name'] ?? '',
                              select: true,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        },
                      ),
                    ),
                    Spacer(),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: "¥"),
                          TextSpan(
                            text: "${item['price']}",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                      style: TextStyle(color: Colors.red),
                    ),
                    SizedBox(height: 4),
                    Stack(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          height: 32,
                          decoration: BoxDecoration(
                            color: Color(0xfffcf4f1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              //进度条
                              Expanded(
                                child: LinearProgressIndicator(
                                  minHeight: 6,
                                  borderRadius: BorderRadius.circular(10),
                                  value: item['percent'] * 0.01,
                                  backgroundColor: Colors.grey[300],
                                  color: Color(0xffEA4027),
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                "已抢 ${item['percent']}%",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xffEA3D3F),
                                ),
                              ),
                              SizedBox(width: 47),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Image.asset(
                            Assets.images.flashSale.qiang.path,
                            width: 81,
                            height: 32,
                          ),
                        ),
                      ],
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

  _buildTabItem(index, {bool isSelected = false}) {
    var item = controller.state.seckillTime[index];
    var styles = {0: Colors.black, 1: Color(0xffE9333C), 2: Color(0xffE9333C)};

    if (item['status'] == 1) {
      return Container(
        decoration: BoxDecoration(
          color: isSelected ? Color(0xfff6f6f6) : Colors.transparent,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: DefaultTextStyle(
          style: TextStyle(color: Colors.white),
          child: Column(
            children: [
              GetBuilder<FlashSaleController>(
                builder: (controller) {
                  var countdowns = countdown(
                    DateTime.fromMillisecondsSinceEpoch(item['stop'] * 1000),
                  );
                  return Row(
                    children: [
                      // Container(
                      //   width: 25,
                      //   height: 20,
                      //   decoration: BoxDecoration(
                      //     color: Colors.black,
                      //     borderRadius: BorderRadius.circular(2),
                      //   ),
                      //   child: Center(child: Text(countdowns?[0] ?? "00")),
                      // ),
                      // Text(":", style: TextStyle(color: Colors.black)),
                      // Container(
                      //   width: 25,
                      //   height: 20,
                      //   decoration: BoxDecoration(
                      //     color: Colors.black,
                      //     borderRadius: BorderRadius.circular(2),
                      //   ),
                      //   child: Center(child: Text(countdowns?[1] ?? "00")),
                      // ),
                      // Text(":", style: TextStyle(color: Colors.black)),
                      // Container(
                      //   width: 25,
                      //   height: 20,
                      //   decoration: BoxDecoration(
                      //     color: Colors.black,
                      //     borderRadius: BorderRadius.circular(2),
                      //   ),
                      //   child: Center(child: Text(countdowns?[2] ?? "00")),
                      // ),
                    ],
                  );
                },
              ),
              Spacer(),
              Text(
                "${item['state']}",
                style: TextStyle(
                  color: isSelected ? Color(0xffE9333C) : Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Color(0xfff6f6f6) : Colors.transparent,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DefaultTextStyle(
        style: TextStyle(
          color: isSelected ? styles[item['status']] : Colors.white,
        ),
        child: Column(
          children: [
            Text("${item['start_time']}", style: TextStyle(fontSize: 18)),
            Spacer(),
            Text("${item['state']}", style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  ///倒计时
  List<String>? countdown(DateTime time) {
    var now = DateTime.now();
    var diff = time.difference(now);
    if (diff.isNegative) {
      return null;
    }
    var hours = diff.inHours;
    var minutes = diff.inMinutes % 60;
    var seconds = diff.inSeconds % 60;
    return [
      hours.toString().padLeft(2, '0'),
      minutes.toString().padLeft(2, '0'),
      seconds.toString().padLeft(2, '0'),
    ];
  }
}
