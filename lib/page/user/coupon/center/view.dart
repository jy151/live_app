import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/coupon.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/category_list.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/user/coupon/center/controller.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CouponCenterView extends GetView<CouponCenterController> {
  const CouponCenterView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CouponCenterController>(
      builder: (controller) {
        return ScrollFadeHeaderScaffold(
          title: '领劵中心',
          backgroundColor: Colors.white,
          appBarInitialColor: Colors.transparent,
          appBarCollapsedColor: Colors.white,
          leadingInitialColor: Colors.black,
          leadingCollapsedColor: Colors.black,
          titleInitialColor: Colors.black,
          titleCollapsedColor: Colors.black,
          body: SmartRefresher(
            controller: controller.refreshController,
            onRefresh: controller.onRefresh,
            onLoading: controller.onLoading,
            enablePullDown: true,
            enablePullUp: true,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 374 / 185,
                    child: Assets.images.coupon.couponHeader.image(),
                  ),
                  Builder(
                    builder: (context) {
                      if (controller.state.list.isEmpty) {
                        return Center(
                          child: Column(
                            children: [
                              SizedBox(height: 100),
                              Assets.images.coupon.empty.image(
                                width: 200,
                                height: 200,
                              ),
                              SizedBox(height: 20),
                              Text("暂无优惠券"),
                            ],
                          ),
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => controller.changeDefaultSort(),
                              child: CategoryItem(
                                label: "默认排序",
                                select: controller.state.defaultOrder == 1,
                              ),
                            ),
                            SizedBox(width: 10),
                            GestureDetector(
                              onTap: () => controller.changeTimeSort(),
                              child: CategoryItem(
                                label: "时间升序",
                                select: controller.state.timeOrder == 1,
                              ),
                            ),
                            SizedBox(width: 10),
                            GestureDetector(
                              onTap: () => controller.changeAmountSort(),
                              child: CategoryItem(
                                label: "金额升序",
                                select: controller.state.amountOrder == 1,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.state.list.length,
                    itemBuilder: (context, index) {
                      var item = controller.state.list[index];
                      return Stack(
                        children: [
                          CouponItem(coupon: item),
                          Positioned(
                            right: 16,
                            top: 16,
                            child: SizedBox(
                              width: 100,
                              height: 24,
                              child: ElevatedButton(
                                onPressed: () {
                                  controller.onReceiveCoupon(item['id']);
                                },
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: Color(0xFFFF0000),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(23),
                                  ),
                                ),
                                child: Text("立即领取",style: TextStyle(color: Colors.white,fontSize: 12),),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
