import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/goods_item.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:live/page/mall/goods/hot_goods/controller.dart';

class HotGoodsView extends GetView<HotGoodsController> {
  @override
  Widget build(BuildContext context) {
    return ScrollFadeHeaderScaffold(
      title: '热门商品',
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
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: const Column(
                children: [
                  SizedBox(height: 8),
                  GoodsItem(),
                  GoodsItem(),
                  GoodsItem(),
                  GoodsItem(),
                  GoodsItem(),
                  GoodsItem(),
                  GoodsItem(),
                  GoodsItem(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
