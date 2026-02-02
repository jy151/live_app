import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/wigets/goods.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/router/app_routers.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:live/wigets/loading_image.dart';
import 'package:live/page/mall/goods/detail/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class GoodsDetailView extends GetView<GoodsDetailController> {
  const GoodsDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GoodsDetailController>(
      builder: (controller) {
        return Stack(
          children: [
            Scaffold(
              backgroundColor: Color(0xfff8f8f8),
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildGoodsBaseInfo(),
                    SizedBox(height: 6),
                    _buildComment(),
                    SizedBox(height: 6),
                    _buildGoodsIntroduce(),
                    SizedBox(height: 64),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                width: Get.width,
                color: Colors.white,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => controller.toChat(),
                          child: Column(
                            children: [
                              Image.asset(
                                Assets.images.goodsDetail.customerService.path,
                                width: 32,
                                height: 32,
                              ),
                              Text("客服", style: TextStyle(fontSize: 10)),
                            ],
                          ),
                        ),
                        SizedBox(width: 32),
                        GestureDetector(
                          onTap: () => controller.toCart(),
                          child: Column(
                            children: [
                              Image.asset(
                                Assets.images.goodsDetail.cart.path,
                                width: 32,
                                height: 32,
                              ),
                              Text("购物车", style: TextStyle(fontSize: 10)),
                            ],
                          ),
                        ),
                        Spacer(),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: controller.addCart,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(32),
                                    bottomLeft: Radius.circular(32),
                                  ),
                                  color: Color(0xffff7100),
                                ),
                                child: Center(
                                  child: Text(
                                    "加入购物车",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => controller.confirmBuy(),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(10),
                                    bottomRight: Radius.circular(10),
                                  ),
                                  color: Color(0xffff3366),
                                ),
                                child: Center(
                                  child: Text(
                                    "立即购买",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGoodsIntroduce() {
    return Column(
      children: [
        Container(
          width: Get.width,
          padding: EdgeInsets.all(12),
          color: Colors.white,
          child: Text(
            "宝贝详情",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        Html(
          data: controller.state.storeInfo['description'] ?? "",
          style: {"img": Style(width: Width(Get.width, Unit.percent))},
          extensions: [
            TagExtension(
              tagsToExtend: {'img'},
              builder: (context) {
                final src = context.attributes['src'] ?? '';
                if (src.isEmpty) return const SizedBox.shrink();
                return CachedNetworkImage(
                  imageUrl: src,
                  width: Get.width,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => LoadingImage(height: 100),
                  errorWidget: (context, url, error) => Errorimage(),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  /// 构建列表
  Widget _buildComment() {
    return Container(
      width: Get.width,
      padding: EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        children: [
          Row(
            children: [
              Text(
                "评价（${controller.state.replyCount}）",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              Spacer(),
              GestureDetector(
                onTap: () => controller.toReply(),
                child: Text(
                  "查看全部",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
              ImageIcon(
                AssetImage(Assets.images.common.right.path),
                size: 12,
                color: Colors.grey,
              ),
            ],
          ),
          SizedBox(height: 12),
          ListView.builder(
            itemCount: controller.state.replyList.length,
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              var item = controller.state.replyList[index];

              return Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.grey,
                        radius: 10,
                        backgroundImage: CachedNetworkImageProvider(
                          item['avatar'] ?? '',
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        "${item['nickname'] ?? '匿名评价'}",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),

                  ///评论
                  SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(child: Text("${item['comment'] ?? ''}")),
                      SizedBox(width: 5),
                      Builder(
                        builder: (context) {
                          if (item['pics'] == null ||
                              item['pics'].length == 0) {
                            return SizedBox.shrink();
                          }
                          return Container(
                            width: 78,
                            height: 78,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadiusDirectional.circular(5),
                              image: DecorationImage(
                                image: CachedNetworkImageProvider(
                                  item['pics'][0] ?? '',
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// 商品基础信息
  Widget _buildGoodsBaseInfo() {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Builder(
                  builder: (context) {
                    /// 如果未 2 则代表选择的是 SKU
                    if (controller.state.selectType == 2) {
                      return CachedNetworkImage(
                        imageUrl: controller.state.skuImage,
                        fit: BoxFit.fill,
                        errorWidget: (context, url, error) => Errorimage(),
                      );
                    }

                    if (controller.state.sliderImage.isEmpty) {
                      return SizedBox.shrink();
                    }
                    return Swiper(
                      autoplay: true,
                      itemCount: controller.state.sliderImage.length,
                      itemBuilder: (context, index) {
                        var item = controller.state.sliderImage[index];
                        return CachedNetworkImage(
                          progressIndicatorBuilder: (context, url, progress) =>
                              LoadingImage(),
                          errorWidget: (context, url, error) => Errorimage(),
                          imageUrl: '$item',
                          fit: BoxFit.fill,
                        );
                      },
                    );
                  },
                ),
              ),
              Positioned.fill(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Image.asset(
                              Assets.images.goodsDetail.back.path,
                              width: 24,
                              height: 24,
                            ),
                          ),
                          Spacer(),
                          // Image.asset(
                          //   Assets.images.goodsDetail.share.path,
                          //   width: 24,
                          //   height: 24,
                          // ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Builder(
            builder: (context) {
              var price = '0.00';
              // var otPrice = '0.00';
              if (controller.state.selectType == 1) {
                price = controller.state.storeInfo['price'] ?? '0.00';
                // otPrice = controller.state.storeInfo['ot_price'] ?? '0.00';
              } else {
                price = controller.state.skuPrice;
                // otPrice = controller.state.skuOtPrice;
              }

              /// 秒杀
              if (controller.state.isSeckill) {
                return DefaultTextStyle(
                  style: TextStyle(color: Colors.white),
                  child: Container(
                    height: 64,
                    color: Color(0xffFF191D),
                    child: Row(
                      children: [
                        SizedBox(width: 8),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: "￥"),
                              TextSpan(
                                text: "$price",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Spacer(),
                        Builder(
                          builder: (context) {
                            final sales = controller.state.selectType == 2
                                ? controller.state.skuSales
                                : (controller.state.storeInfo['sales'] ?? 0);
                            return Text(
                              "已售：$sales",
                              style: TextStyle(fontSize: 12),
                            );
                          },
                        ),
                        SizedBox(width: 16),

                        /// 秒杀倒计时
                        Builder(
                          builder: (context) {
                            /// 即将开始
                            if (controller.state.status == 2) {
                              return Stack(
                                children: [
                                  Assets.images.goodsDetail.start.image(
                                    height: 64,
                                    width: 134,
                                  ),
                                  Positioned(
                                    right: 16,
                                    top: 0,
                                    bottom: 0,
                                    child: Center(
                                      child: Text(
                                        "即将开始",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: .bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }
                            if (controller.state.status == 1) {
                              return Stack(
                                children: [
                                  Assets.images.goodsDetail.skillBg.image(
                                    height: 64,
                                    width: 134,
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 16,
                                    child: Text(
                                      "限时秒杀",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: .bold,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    right: 16,
                                    child: Obx(
                                      () => Text(
                                        "${controller.state.countdown}",
                                        // "距离结束:${arr[0]}:${arr[1]}:${arr[2]}",
                                        // style: TextStyle(fontSize: 10),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            } else {
                              return Stack(
                                children: [
                                  Assets.images.goodsDetail.stop.image(
                                    height: 64,
                                    width: 134,
                                  ),
                                  Positioned(
                                    right: 16,
                                    top: 0,
                                    bottom: 0,
                                    child: Center(
                                      child: Text(
                                        "活动已结束",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: .bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }
              return Container(
                height: 64,
                color: Color(0xffFF191D),
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 22),
                child: DefaultTextStyle(
                  style: TextStyle(color: Colors.white),
                  child: Builder(
                    builder: (context) {
                      return Row(
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: "￥"),
                                TextSpan(
                                  text: "$price",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Spacer(),
                          Builder(
                            builder: (context) {
                              final sales = controller.state.selectType == 2
                                  ? controller.state.skuSales
                                  : (controller.state.storeInfo['sales'] ?? 0);
                              return Text(
                                "已售：$sales",
                                style: TextStyle(fontSize: 12),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),

          ///名称和SKU
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12),
            width: Get.width,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    controller.changeSelectType(1);
                  },
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      image: DecorationImage(
                        image: CachedNetworkImageProvider(
                          controller.state.storeInfo['image'] ?? '',
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Column(
                  children: [
                    Text(
                      "${controller.state.productValue.isEmpty ? 1 : controller.state.productValue.length}款",
                      style: TextStyle(fontSize: 12),
                    ),
                    Text("可选", style: TextStyle(fontSize: 12)),
                  ],
                ),
                SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Builder(
                        builder: (context) {
                          if (controller.state.productValue.isEmpty) {
                            return SizedBox.shrink();
                          }
                          return Row(
                            children: Map.from(controller.state.productValue)
                                .entries
                                .map((item) {
                                  return GestureDetector(
                                    onTap: () {
                                      controller.selectSkuImage(
                                        item.key,
                                        item.value,
                                      );
                                    },
                                    child: Container(
                                      clipBehavior: Clip.hardEdge,
                                      width: 46,
                                      height: 46,
                                      margin: EdgeInsets.only(left: 10),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: CachedNetworkImage(
                                        imageUrl: item.value['image'] ?? '',
                                        errorWidget: (context, url, error) =>
                                            Errorimage(),
                                      ),
                                    ),
                                  );
                                })
                                .toList(),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Builder(
              builder: (context) {
                if (controller.state.isSeckill) {
                  return Text(
                    controller.state.storeInfo['title'] ?? '',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  );
                }
                return Text(
                  controller.state.storeInfo['store_name'] ?? '',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                );
              },
            ),
          ),
          SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 20,
                    width: 200,
                    child: Builder(
                      builder: (context) {
                        if (controller.state.storeInfo.isEmpty ||
                            controller.state.storeInfo['store_label'] == null) {
                          return SizedBox.shrink();
                        }
                        return ListView.builder(
                          itemCount:
                              controller.state.storeInfo['store_label'].length,
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (context, index) {
                            var item = controller
                                .state
                                .storeInfo['store_label'][index];
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: GoodsTag(text: item['label_name'] ?? ''),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),

                Text(
                  "库存：${controller.state.storeInfo['stock'] ?? 0}",
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
        ],
      ),
    );
  }
}
