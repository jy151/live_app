import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/goods_item.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:live/page/mall/goods/explosive_goods/controller.dart';

class ExplosiveGoodsView extends GetView<ExplosiveGoodsController> {
  const ExplosiveGoodsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ScrollFadeHeaderScaffold(
      title: '爆款商品',
      backgroundColor: Colors.red,
      appBarInitialColor: Colors.transparent,
      appBarCollapsedColor: Colors.white,
      leadingInitialColor: Colors.white,
      leadingCollapsedColor: Colors.black,
      titleInitialColor: Colors.transparent,
      titleCollapsedColor: Colors.black,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 头图
            Image.asset(
              Assets.images.explosiveGoods.bg.path,
              fit: BoxFit.fitWidth,
              width: double.infinity,
              alignment: Alignment.topCenter,
            ),
            // 白色内容区
            Container(
              constraints: BoxConstraints(minHeight: Get.height - 232),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: const Column(
                children: [
                  SizedBox(height: 8),
                  HorizontalGoodsItem(),
                  HorizontalGoodsItem(),
                  HorizontalGoodsItem(),
                  HorizontalGoodsItem(),
                  HorizontalGoodsItem(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
