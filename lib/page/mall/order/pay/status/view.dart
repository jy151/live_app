import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/goods.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/goods_item.dart';
import 'package:live/router/app_routers.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/mall/order/pay/status/controller.dart';

class PayStatusView extends GetView<PayStatusController> {
  const PayStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PayStatusController>(
      builder: (controller) {
        return Scaffold(
          appBar: _buildAppBar(title: "提示"),
          body: SmartRefresher(
            controller: controller.refreshController,
            onRefresh: controller.onRefresh,
            onLoading: controller.onLoading,
            enablePullDown: true,
            enablePullUp: true,

            child: SingleChildScrollView(
              child: SizedBox(
                width: Get.width,
                child: Column(
                  children: [
                    SizedBox(height: 90),
                    Image.asset(
                      Assets.images.common.success.path,
                      width: 117,
                      height: 70,
                    ),
                    SizedBox(height: 14),
                    Text(
                      "支付成功",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 30, right: 8),
                            child: SizedBox(
                              height: 31,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: Size(80, 31),
                                  side: BorderSide(
                                    color: Color(0xFF999999),
                                    width: 1,
                                  ),
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(33),
                                  ),
                                ),
                                onPressed: () {
                                  // 返回首页
                                  Get.offAllNamed('/mall/tabs');
                                },
                                child: Text(
                                  "返回首页",
                                  style: TextStyle(
                                    color: Color(0xFF999999),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 30, left: 8),
                            child: SizedBox(
                              height: 31,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: Size(80, 31),
                                  side: BorderSide(
                                    color: Color(0xFF999999),
                                    width: 1,
                                  ),
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(33),
                                  ),
                                ),
                                onPressed: () {
                                  // 查看订单
                                  Get.toNamed(
                                    AppRouters.mall_order_history,
                                    arguments: {"status": null},
                                  );
                                },
                                child: Text(
                                  "查看订单",
                                  style: TextStyle(
                                    color: Color(0xFF999999),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Align(
                        alignment: .topLeft,
                        child: Text(
                          "精选好物",
                          style: TextStyle(fontSize: 16, fontWeight: .w600),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    SizedBox(
                      width: Get.width,
                      child: WaterfallFlow.builder(
                        //cacheExtent: 0.0,
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: controller.state.goodsList.length,
                        gridDelegate:
                            SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 5.0,
                              mainAxisSpacing: 5.0,
                            ),
                        itemBuilder: (BuildContext context, int index) {
                          var item = controller.state.goodsList[index];
                          return GoodsItem(item: item);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar({String title = "提示"}) {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text(title, style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
