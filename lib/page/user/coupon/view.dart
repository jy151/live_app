import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/coupon.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/category_list.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// 优惠券
class CouponView extends GetView<CouponController> {
  const CouponView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CouponController>(
      builder: (controller) {
        return Scaffold(
          appBar: _buildAppBar(),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => controller.changeStatus(0),
                      child: CategoryItem(
                        label: "待处理（${controller.state.numObj["not_used"]}张）",
                        select: controller.state.status == 0,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => controller.changeStatus(1),
                      child: CategoryItem(
                        label: "已使用（${controller.state.numObj["used"]}张）",
                        select: controller.state.status == 1,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => controller.changeStatus(2),
                      child: CategoryItem(
                        label: "已失效（${controller.state.numObj["expired"]}张）",
                        select: controller.state.status == 2,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SmartRefresher(
                  controller: controller.state.refreshController,
                  onRefresh: controller.onRefresh,
                  onLoading: controller.onLoading,
                  enablePullDown: true,
                  enablePullUp: true,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (controller.state.list.isNotEmpty)
                          ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            padding: EdgeInsetsGeometry.symmetric(
                              horizontal: 16,
                            ),
                            itemCount: controller.state.list.length,
                            itemBuilder: (context, index) {
                              var status = 'normal';
                              if (controller.state.list[index]["status"] ==
                                  '已使用') {
                                status = 'used2';
                              } else if (controller
                                      .state
                                      .list[index]["status"] ==
                                  '已过期') {
                                status = 'expired';
                              }
                              return CouponItem(
                                coupon: controller.state.list[index],
                                status: status,
                              );
                            },
                          ),
                        if (controller.state.list.isEmpty)
                          Column(
                            children: [
                              SizedBox(height: 100),
                              Assets.images.coupon.empty.image(
                                width: 200,
                                height: 200,
                              ),
                              Text(
                                "暂无优惠券",
                                style: TextStyle(color: Colors.black),
                              ),
                            ],
                          ),
                      ],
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
