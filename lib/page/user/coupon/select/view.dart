import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/coupon.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter/src/widgets/framework.dart';

class CouponSelectView extends GetView<CouponSelectController> {
  const CouponSelectView({super.key});

  @override
  Widget build(BuildContext context) {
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
              itemCount: 10,
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    CouponItem(invalid: false),
                    Positioned(
                      top: 16,
                      right: 16,
                      child: _buildCheckBox(select: true),
                    ),
                  ],
                );
              },
            ),
          ),
          SizedBox(height: 16),
          SafeArea(
            top: false,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16),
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
                onPressed: () {},
                child: Text(
                  "新增收货地址",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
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
