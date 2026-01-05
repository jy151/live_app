import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/goods_item.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:live/page/mall/goods/explosive_goods/controller.dart';

class ExplosiveGoodsView extends GetView<ExplosiveGoodsController> {
  const ExplosiveGoodsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ScrollFadeHeaderScaffold(
      title: '爆款商品',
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
        enablePullUp: true,
        enablePullDown: true,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 头图
              Container(
                color: Colors.red,
                child: Image.asset(
                  Assets.images.explosiveGoods.bg.path,
                  fit: BoxFit.fitWidth,
                  width: double.infinity,
                  alignment: Alignment.topCenter,
                ),
              ),
              // 白色内容区
              Transform.translate(
                offset: Offset(0, -20),
                child: Container(
                  constraints: BoxConstraints(minHeight: Get.height - 252),
                  padding: EdgeInsets.only(top: 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: GetBuilder<ExplosiveGoodsController>(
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
