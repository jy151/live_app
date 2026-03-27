import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:live/page/mall/tabs/all_goods/cart/controller.dart';

class AllGoodsCartView extends GetView<AllGoodsCartController> {
  const AllGoodsCartView({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Get.height * 0.7,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  SizedBox(
                    height: 50,
                    child: Row(
                      children: [
                        Text(
                          "购物车",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        GetBuilder<AllGoodsCartController>(
                          builder: (controller) {
                            return Text(
                              "（共${controller.state.valid.length}件商品）",
                            );
                          },
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () => controller.deleteCartIds(),
                          child: Text("清空"),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GetBuilder<AllGoodsCartController>(
                      builder: (controller) {
                        return ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: controller.state.valid.length,
                          itemBuilder: (context, index) {
                            var item = controller.state.valid[index];
                            var productInfo = item['productInfo'];
                            var attrInfo = productInfo['attrInfo'];
                            return Container(
                              height: 118,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              margin: EdgeInsets.only(bottom: 12),
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    clipBehavior: Clip.hardEdge,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: CachedNetworkImage(
                                      imageUrl: productInfo['image'] ?? "",
                                      errorWidget: (context, url, error) =>
                                          Errorimage(),
                                      fit: BoxFit.cover,
                                      width: 90,
                                      height: 90,
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(height: 4),
                                        Text(
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          "${productInfo['store_name']}",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          "规格：${attrInfo?['suk'] ?? ''}",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                        Spacer(),
                                        Row(
                                          children: [
                                            Text.rich(
                                              TextSpan(
                                                children: [
                                                  TextSpan(text: "¥"),
                                                  TextSpan(
                                                    text: getPriceUnit(
                                                      attrInfo?['price'],
                                                      type: 0,
                                                    ),
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text:
                                                        ".${getPriceUnit(attrInfo?['price'], type: 1)}",
                                                  ),
                                                ],
                                              ),
                                              style: TextStyle(
                                                color: fromCssColor("#F15D39"),
                                              ),
                                            ),
                                            Spacer(),
                                            Visibility(
                                              visible: item['cart_num'] > 1,
                                              child: GestureDetector(
                                                onTap: () =>
                                                    controller.subCartNum(item),
                                                child: Image.asset(
                                                  Assets
                                                      .images
                                                      .common
                                                      .minus
                                                      .path,
                                                  width: 16,
                                                  height: 16,
                                                ),
                                              ),
                                            ),

                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                  ),
                                              child: Text(
                                                "${item['cart_num']}",
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ),

                                            GestureDetector(
                                              onTap: () =>
                                                  controller.sumCartNum(item),
                                              child: Image.asset(
                                                Assets.images.common.add.path,
                                                width: 16,
                                                height: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 4),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          //合计
          GetBuilder<AllGoodsCartController>(
            builder: (controller) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Image.asset(
                        Assets.images.common.car2.path,
                        height: 32,
                        width: 32,
                      ),
                      SizedBox(width: 25),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: "¥"),
                            TextSpan(
                              text: getPriceUnit(
                                controller.state.sumPrice,
                                type: 0,
                              ),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 20,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ".${getPriceUnit(controller.state.sumPrice, type: 1)}",
                            ),
                          ],
                        ),
                        style: TextStyle(color: fromCssColor("#F15D39")),
                      ),
                      Spacer(),
                      SizedBox(
                        height: 36,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: fromCssColor("#C66518"),

                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.symmetric(horizontal: 16),
                          ),
                          onPressed: () => controller.toPayment(),
                          child: Text("去结算（${controller.state.cartCount}）"),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
