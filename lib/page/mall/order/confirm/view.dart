import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:live/page/mall/order/confirm/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class OrderConfirmView extends GetView<OrderConfirmController> {
  const OrderConfirmView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderConfirmController>(
      builder: (controller) {
        return KeyboardDismissOnTap(
          child: Stack(
            children: [
              Scaffold(
                backgroundColor: Color(0xfff8f8f8),
                appBar: _buildAppBar(),
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      //地址
                      _buildAddress(),
                      SizedBox(height: 12),
                      //配送方式
                      _buildDistributionMode(),
                      SizedBox(height: 12),

                      /// 购物车列表
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: controller.state.cartList.length,
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index) {
                          return _buildGoodsItem(index);
                        },
                      ),
                      //留言
                      _buildComment(),
                      //价格明细
                      SizedBox(height: 12),
                      Builder(
                        builder: (context) {
                          if (controller.state.isPoints) {
                            return SizedBox.shrink();
                          }
                          return _buildPriceDetail(context);
                        },
                      ),
                      SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
              Positioned(bottom: 0, child: _buildConfirm()),
              Positioned.fill(
                child: Builder(
                  builder: (context) {
                    if (!controller.state.isPermissionIng) {
                      return SizedBox.shrink();
                    }
                    return GlassContainer(
                      height: Get.height,
                      width: Get.width,
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(0),
                      borderColor: Colors.transparent,
                      borderWidth: 0,
                    );
                  }
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConfirm() {
    return Container(
      width: Get.width,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Builder(
              builder: (context) {
                if (controller.state.isPoints) {
                  return Text(
                    "积分：${controller.state.totalIntegral}",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  );
                }
                return Text(
                  "￥${controller.state.totalPrice}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xffFF6700),
                  ),
                );
              },
            ),
            Spacer(),
            SizedBox(
              height: 31,
              width: 90,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Color(0xffFF6700),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  controller.createOrder();
                  // Get.toNamed(AppRouters.mall_order_pay);
                },
                child: Center(
                  child: Text("提交订单", style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceDetail(BuildContext context) {
    return Container(
      width: Get.width,
      padding: EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "价格明细",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 10),
            child: Row(
              children: [
                Text("优惠劵"),
                Spacer(),
                GestureDetector(
                  onTap: () => controller.showCoupons(),
                  child: Builder(
                    builder: (context) {
                      if (controller.state.couponId != '0') {
                        return Text(controller.state.couponTitle);
                      }
                      return Text("请选择", style: TextStyle(color: Colors.grey));
                    },
                  ),
                ),
                ImageIcon(
                  AssetImage(Assets.images.common.right.path),
                  size: 18,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 10),
            child: Row(
              children: [
                Text("商品总价"),
                Spacer(),
                Text("￥", style: TextStyle(fontSize: 16)),
                Text(
                  "${controller.state.priceGroup['sumPrice']}",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          if ((double.tryParse(
                    controller.state.priceGroup['storePostage']?.toString() ??
                        '0',
                  ) ??
                  0) >
              0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Text("配送运费"),
                  Spacer(),
                  Text(
                    "￥${((double.tryParse(controller.state.priceGroup['storePostage']?.toString() ?? '0') ?? 0) + (double.tryParse(controller.state.priceGroup['storePostageDiscount']?.toString() ?? '0') ?? 0)).toStringAsFixed(2)}",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 10),
            child: Row(
              children: [
                Text("优惠劵抵扣"),
                Spacer(),
                Text(
                  "￥-${controller.state.coupon_price}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xffFF6700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ///留言
  Widget _buildComment() {
    return Container(
      padding: EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Builder(
            builder: (context) {
              if (!controller.state.isDisplay.contains('2')) {
                return SizedBox.shrink();
              }
              return StatefulBuilder(
                builder: (context, setState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12),
                      Text("联系人", style: TextStyle(fontSize: 16)),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Color(0xffF1F1F1)),
                        ),
                        height: 48,
                        child: TextField(
                          controller: TextEditingController(
                            text: controller.state.contacts,
                          ),
                          onChanged: (value) {
                            controller.state.contacts = value;
                          },
                          decoration: InputDecoration(
                            isCollapsed: false,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            hintText: "联系人",
                          ),
                        ),
                      ),
                      SizedBox(height: 12),
                      Text("联系人电话", style: TextStyle(fontSize: 16)),
                      SizedBox(height: 12),
                      Container(
                        height: 48,
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Color(0xffF1F1F1)),
                        ),
                        child: TextField(
                          controller: TextEditingController(
                            text: controller.state.contactsTel,
                          ),
                          onChanged: (value) {
                            controller.state.contactsTel = value;
                          },
                          decoration: InputDecoration(
                            isCollapsed: false,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            hintText: "联系人电话",
                          ),
                        ),
                      ),
                      SizedBox(height: 12),
                    ],
                  );
                },
              );
            },
          ),

          Text("留言", style: TextStyle(fontSize: 16)),
          SizedBox(height: 12),
          Container(
            height: 94,
            padding: EdgeInsets.all(5),
            decoration: BoxDecoration(
              borderRadius: BorderRadiusGeometry.circular(4),
              border: Border.all(color: Color(0xffF1F1F1)),
            ),
            child: TextField(
              onChanged: (value) {
                controller.state.remark = value;
              },
              maxLines: 10,
              decoration: InputDecoration(
                isCollapsed: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: "请输入留言",
              ),
            ),
          ),
        ],
      ),
    );
  } 

  Widget _buildGoodsItem(int index) {
    var item = controller.state.cartList[index];
    var productInfo = item['productInfo'];
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),

      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
            child: CachedNetworkImage(
              errorWidget: (context, url, error) => Errorimage(),
              imageUrl: productInfo['image'] ?? '',
              fit: BoxFit.cover,
              width: 120,
              height: 120,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Text(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  productInfo['store_name'] ?? '',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  "规格：${productInfo['attrInfo']['suk']}",
                  style: TextStyle(color: Colors.grey),
                ),
                Spacer(),
                Row(
                  children: [
                    Builder(
                      builder: (context) {
                        if (controller.state.isPoints) {
                          return Text(
                            "${productInfo['attrInfo']['integral']}积分",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          );
                        }
                        return Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: "¥"),
                              TextSpan(
                                text: getPriceUnit(
                                  productInfo['attrInfo']['price'],
                                  type: 0,
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 20,
                                ),
                              ),
                              TextSpan(
                                text:
                                    ".${getPriceUnit(productInfo['attrInfo']['price'], type: 1)}",
                              ),
                            ],
                          ),
                          style: TextStyle(color: fromCssColor("#F15D39")),
                        );
                      },
                    ),
                    Spacer(),
                    Builder(
                      builder: (context) {
                        if (controller.state.isPoints) {
                          return SizedBox.shrink();
                        }
                        return Visibility(
                          visible: item['cart_num'] > 1,
                          child: GestureDetector(
                            onTap: () => controller.subNum(item),
                            child: Image.asset(
                              Assets.images.common.minus.path,
                              width: 16,
                              height: 16,
                            ),
                          ),
                        );
                      },
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "${item['cart_num'] ?? 1} 件",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ),

                    Builder(
                      builder: (context) {
                        if (controller.state.isPoints) {
                          return SizedBox.shrink();
                        }
                        return GestureDetector(
                          onTap: () => controller.addNum(item),
                          child: Image.asset(
                            Assets.images.common.add.path,
                            width: 16,
                            height: 16,
                          ),
                        );
                      },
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
  }

  ///配送方式
  Widget _buildDistributionMode() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(12),
      child: Row(
        children: [
          Image.asset(Assets.images.order.shop.path, width: 24, height: 24),
          SizedBox(width: 6),
          Builder(
            builder: (context) {
              if (controller.state.isDisplay.contains('2')) {
                return Text(
                  "门店核销",
                  style: TextStyle(fontWeight: FontWeight.w500),
                );
              }
              return Text(
                "商城配送",
                style: TextStyle(fontWeight: FontWeight.w500),
              );
            },
          ),
        ],
      ),
    );
  }

  /// 地址设置
  Widget _buildAddress() {
    return GestureDetector(
      onTap: () => controller.showSelectAddress(),
      child: Container(
        color: Colors.white,
        padding: EdgeInsets.all(12),
        child: Builder(
          builder: (context) {
            //门店自提
            if (controller.state.isDisplay.contains('2')) {
              return Row(
                children: [
                  Image.asset(
                    Assets.images.common.local.path,
                    width: 24,
                    height: 24,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${controller.state.storeInfo['name'] ?? ''}",
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Row(
                          children: [
                            Text(
                              "${controller.state.storeInfo['address'] ?? ''}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Spacer(),
                            Text(
                              '${controller.state.storeInfo['range'] ?? '0'} km',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Row(
              children: [
                Image.asset(
                  Assets.images.common.local.path,
                  width: 24,
                  height: 24,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "${controller.state.address['detail'] ?? '暂无地址'}",
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),

                          Text(
                            "修改",
                            style: TextStyle(color: Color(0xffFF6700)),
                          ),
                          ImageIcon(
                            AssetImage(Assets.images.common.right.path),
                            size: 18,
                            color: Color(0xffFF6700),
                          ),
                        ],
                      ),
                      Text(
                        "${controller.state.address['province'] ?? ''} ${controller.state.address['city'] ?? ''} ${controller.state.address['district'] ?? ''} ${controller.state.address['street'] ?? ''}",
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        "${controller.state.address['real_name'] ?? ''} ${controller.state.address['phone'] ?? ''}",
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("提交订单", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
