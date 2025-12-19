import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/wigets/category_list.dart';
import 'package:live/wigets/coupon.dart';

import 'controller.dart';

/// 优惠券
class CouponView extends GetView<CouponController> {
  const CouponView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CategoryItem(label: "待处理（2张）", select: true),
                CategoryItem(label: "已使用（1张）", select: false),
                CategoryItem(label: "已失效（7张）", select: false),
              ],
            ),
          ),
          Expanded(

            child: ListView.builder(
              padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
              itemCount: 10,
              itemBuilder: (context, index) => CouponItem(),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('我的优惠券', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
