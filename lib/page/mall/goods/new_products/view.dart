import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/goods_item.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:live/page/mall/goods/new_products/controller.dart';

class NewProductsView extends GetView<NewProductsController> {
  @override
  Widget build(BuildContext context) {
    return ScrollFadeHeaderScaffold(
      title: '新品上市',
      appBarInitialColor: Colors.transparent,
      appBarCollapsedColor: Colors.white,
      leadingInitialColor: Colors.white,
      leadingCollapsedColor: Colors.black,
      titleInitialColor: Colors.transparent,
      backgroundColor: Colors.red,
      titleCollapsedColor: Colors.black,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 头图
            Image.asset(
              Assets.images.newProducts.bg.path,
              fit: BoxFit.cover,
              width: double.infinity,
              alignment: Alignment.topCenter,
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
