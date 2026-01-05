import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/goods_item.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:live/page/mall/goods/hot_goods/controller.dart';

class HotGoodsView extends GetView<HotGoodsController> {
  const HotGoodsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ScrollFadeHeaderScaffold(
      title: '热门商品',
      backgroundColor: Colors.white,
      appBarInitialColor: Colors.transparent,
      appBarCollapsedColor: Colors.white,
      leadingInitialColor: Colors.white,
      leadingCollapsedColor: Colors.black,
      titleInitialColor: Colors.transparent,
      titleCollapsedColor: Colors.black,
      body: SmartRefresher(
        controller: controller.refreshController,
        onRefresh: controller.onRefresh,
        onLoading: controller.onLoading,
        enablePullDown: true,
        enablePullUp: true,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 头图，作为内容的一部分
              AspectRatio(
                aspectRatio: 375 / 237,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.red,
                    image: DecorationImage(
                      image: AssetImage(Assets.images.hotGoods.bg.path),
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ),
              ),
              // 白色内容区
              // 白色内容区
              Transform.translate(
                offset: Offset(0, -20),
                child: Container(
                  constraints: BoxConstraints(minHeight: Get.height - 257),
                  padding: EdgeInsets.only(top: 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: GetBuilder<HotGoodsController>(
                    builder: (controller) {
                      return controller.state.list.isEmpty
                          ? Column(
                              children: [
                                Column(
                                  children: [
                                    Image.asset(
                                      Assets.images.common.empty.path,
                                      height: 200,
                                      width: 200,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16),
                                Text(
                                  '暂无数据',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemBuilder: (context, index) =>
                                  HorizontalGoodsItem(
                                    goods: controller.state.list[index],
                                  ),
                              itemCount: controller.state.list.length,
                            );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
