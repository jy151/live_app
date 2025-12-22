import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/coupon.dart';
import 'package:live/wigets/category_list.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/mall/tabs/shopping_cart/coupons/controller.dart';

class CouponsView extends GetView<CouponsController> {
  const CouponsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      width: double.infinity,
      height: Get.height * 0.6,
      child: GetBuilder<CouponsController>(
        builder: (context) {
          return Column(
            children: [
              SizedBox(height: 8),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => controller.changeType(0),
                    child: CategoryItem(
                      label: "通用券",
                      select: controller.state.type == 0,
                    ),
                  ),
                  SizedBox(width: 20),
                  GestureDetector(
                    onTap: () => controller.changeType(2),
                    child: CategoryItem(
                      label: "商品券",
                      select: controller.state.type == 2,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Expanded(
                child: SmartRefresher(
                  enablePullDown: false,
                  enablePullUp: true,
                  controller: controller.state.refreshController,
                  onLoading: () => controller.onLoadMore(),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: controller.state.coupons.length,
                    itemBuilder: (context, index) {
                      var item = controller.state.coupons[index];
                      return Stack(
                        children: [
                          CouponItem(
                            coupon: item,
                            status: item["is_use"] ? "used" : "normal",
                          ),
                          Builder(
                            builder: (context) {
                              false;
                              return Positioned(
                                right: 16,
                                top: 16,
                                child: SizedBox(
                                  width: 80,
                                  height: 24,
                                  child: ElevatedButton(
                                    onPressed: () => controller.useCoupon(item),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFFFF0000),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(23),
                                      ),
                                      padding: EdgeInsets
                                          .zero, // Ensures exact height/width
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      item["is_use"] ? "去使用" : "立即领取",
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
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
