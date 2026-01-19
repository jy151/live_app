import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/service/user_service.dart';
import 'package:live/wigets/category_list.dart';
import 'package:live/wigets/loading_image.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/mall/sale/points/controller.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PointsView extends GetView<PointsController> {
  PointsView({super.key});
  final userService = Get.find<UserService>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PointsController>(
      builder: (controller) {
        return ScrollFadeHeaderScaffold(
          title: '积分商城',
          backgroundColor: Colors.white,
          appBarInitialColor: Colors.transparent,
          appBarCollapsedColor: Colors.white,
          leadingInitialColor: Colors.white,
          leadingCollapsedColor: Colors.black,
          titleInitialColor: Colors.white,
          titleCollapsedColor: Colors.black,
          actions: [
            GestureDetector(
              onTap: () => controller.toHistory(),
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text("兑换记录"),
              )
            ),
          ],
          body: SmartRefresher(
            controller: controller.refreshController,
            onRefresh: () => controller.onRefresh(),
            onLoading: () => controller.onLoading(),
            enablePullDown: true,
            enablePullUp: true,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Assets.images.points.header.image(fit: BoxFit.fitWidth),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Text(
                              "积分兑好物",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              "${userService.user.value.integral ?? '0'}",
                              textAlign: TextAlign.left,
                              style: TextStyle(
                                color: Color(0xFFFFFFFF),
                                fontSize: 36,
                                fontWeight: FontWeight.w600,
                                height:
                                    50 / 36, // line-height divided by font-size
                                letterSpacing: 2,
                                shadows: [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                    color: Color.fromRGBO(211, 56, 0, 0.86),
                                  ),
                                ],
                                fontStyle: FontStyle.normal,
                                // Not transforming the text for text-transform: none
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 40,
                    width: MediaQuery.of(context).size.width,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.state.ranges.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => controller.selectRange(index),
                          child: _buildRangeItem(context, index),
                        );
                      },
                    ),
                  ),
                  WaterfallFlow.builder(
                    //cacheExtent: 0.0,
                    padding: EdgeInsets.symmetric(horizontal: 9, vertical: 9),
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: controller.state.list.length,
                    gridDelegate:
                        SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 5.0,
                          mainAxisSpacing: 5.0,
                        ),
                    itemBuilder: (BuildContext context, int index) {
                      return GestureDetector(
                        onTap: () => controller.toGoods(index),

                        child: _buildGoodsItem(context, index),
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

  Widget _buildGoodsItem(BuildContext context, int index) {
    var item = controller.state.list[index];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fromCssColor("#F5F5F5"), width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Center(
            child: CachedNetworkImage(
              imageUrl: item['image'],
              fit: BoxFit.fitWidth,
              errorWidget: (context, url, error) => Errorimage(),
              placeholder: (context, url) => LoadingImage(),
            ),
          ),
          SizedBox(height: 8),
          Text(item['title']),
          Text(
            "${item['integral'] ?? '0'}积分",
            style: TextStyle(
              fontSize: 20,
              color: fromCssColor("#F15D39"),
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            "已有${item['sales']}兑换",
            style: TextStyle(fontSize: 12, color: fromCssColor("#999999")),
          ),
        ],
      ),
    );
  }

  Widget _buildRangeItem(BuildContext context, int index) {
    var item = controller.state.ranges[index];
    return Padding(
      padding: EdgeInsets.only(left: 10, top: 16),
      child: Builder(
        builder: (context) {
          if (index == 0) {
            return CategoryItem(
              label: "$item",
              select: controller.state.rangeIndex == index,
            );
          }
          return CategoryItem(
            label: "$item 积分",
            select: controller.state.rangeIndex == index,
          );
        },
      ),
    );
  }

  // Widget _buildGoodsList() {
  //   return ListView.builder(
  //     itemBuilder: (context, index) {
  //       return Text("积分商城");
  //     },
  //   );
  // }

  // PreferredSizeWidget _buildAppBar() {
  //   return AppBar(
  //     backgroundColor: Colors.white,
  //     shadowColor: Colors.transparent,
  //     title: Text('积分商城', style: TextStyle(color: Colors.black)),
  //     iconTheme: IconThemeData(color: Colors.black),
  //     centerTitle: true,
  //   );
  // }
}
