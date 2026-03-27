import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/coupon.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:live/page/mall/tabs/shopping_cart/coupons/controller.dart';


class OrderCouponView extends GetView<OrderCouponController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderCouponController>(
      builder: (controller) {
        return Container(
          width: Get.width,
          height: Get.height * 0.6,
          color: Colors.white,
          child: Column(
            children: [
              SizedBox(height: 16),
              Center(
                child: Text(
                  "优惠券",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: controller.state.couponList.length,
                  itemBuilder: (context, index) {
                    var item = controller.state.couponList[index];
                    var id = item['id'].toString();
                    return GestureDetector(
                      onTap: () => controller.select(item),
                      child: Stack(
                        children: [
                          CouponItem(coupon: item),
                          Positioned(
                            top: 16,
                            right: 16,
                            child: _buildCheckBox(
                              select: controller.state.selectId == id,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 16),
              SafeArea(
                top: false,
                child: Container(
                  padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
                  width: Get.width,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10), // 圆角大小
                      ),
                      backgroundColor: Color.fromRGBO(198, 101, 24, 1),
                      shadowColor: WidgetStateColor.transparent,
                    ),
                    onPressed: () async {
                      await Get.toNamed(AppRouters.user_coupon_center);
                      await Get.find<CouponsController>().init();
                    },
                    child: Text(
                      "优惠券列表",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCheckBox({bool select = false}) {
    if (select) {
      return Image.asset(
        Assets.images.coupon.select.path,
        height: 18,
        width: 18,
      );
    }
    return Image.asset(
      Assets.images.coupon.unSelect.path,
      height: 18,
      width: 18,
    );
  }
}
