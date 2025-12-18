import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/mall/goods/explosive_goods/controller.dart';
import 'package:live/wigets/goods_item.dart';

class ExplosiveGoodsView extends GetView<ExplosiveGoodsController> {
  const ExplosiveGoodsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),

          /// 白色内容区
          SliverToBoxAdapter(
            child: Container(
              constraints: BoxConstraints(minHeight: Get.height - 200),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                children: const [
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
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 200, // 展开高度
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final top = constraints.biggest.height;
          final collapsedHeight =
              kToolbarHeight + MediaQuery.of(context).padding.top;
          // 0 ~ 1（30px 内完成渐变）
          final progress = ((collapsedHeight + 30 - top) / 30).clamp(0.0, 1.0);

          final bgColor = Color.lerp(
            Colors.transparent,
            Colors.white,
            progress,
          )!;
          final iconColor = Color.lerp(Colors.white, Colors.black, progress)!;
          final titleColor = Color.lerp(
            Colors.transparent,
            Colors.black,
            progress,
          )!;
          return Stack(
            fit: StackFit.expand,
            children: [
              // 头图
              Image.asset(
                Assets.images.explosiveGoods.bg.path,
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
              ),

              // 渐变 AppBar 背景
              Container(color: bgColor),
              // 返回按钮固定在左上角
              SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back, color: iconColor),
                          onPressed: Get.back,
                        ),
                        Text(
                          "爆款商品",
                          style: TextStyle(
                            color: titleColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
