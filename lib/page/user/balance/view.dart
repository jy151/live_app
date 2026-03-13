import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/goods.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/wigets/loading_image.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/user/balance/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BalanceView extends GetView<BalanceController> {
  BalanceView({super.key});
  UserService userService = Get.find<UserService>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BalanceController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: _buildAppBar(),
          body: SmartRefresher(
            controller: controller.refreshController,
            onRefresh: controller.onRefresh,
            onLoading: controller.onLoading,
            enablePullDown: true,
            enablePullUp: true,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBaseInfoCard(),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        _buildButton(
                          text: "消费记录",
                          iconPath: Assets.images.balance.consumption.path,
                          onTap: () {
                            Get.toNamed(
                              "${AppRouters.user_balance}/consumption_history",
                              arguments: {'type': 1},
                            );
                          },
                        ),
                        SizedBox(width: 12),
                        _buildButton(
                          text: "收益记录",
                          iconPath: Assets.images.balance.more.path,
                          onTap: () {
                            Get.toNamed(
                              "${AppRouters.user_balance}/consumption_history",
                              arguments: {'type': 2},
                            );
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      "精选好物",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 12),
                    _buildGoodsList(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGoodsList() {
    return //商品列表
    WaterfallFlow.builder(
      //cacheExtent: 0.0,
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: controller.state.list.length,
      gridDelegate: SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 5.0,
        mainAxisSpacing: 5.0,
      ),
      itemBuilder: (BuildContext context, int index) {
        return GoodsItem(item: controller.state.list[index]);
      },
    );
  }

  Widget _buildButton({
    required String iconPath,
    required String text,
    Function()? onTap,
  }) {
    return Expanded(
      child: SizedBox(
        height: 34,
        child: OutlinedButton(
          onPressed: () => onTap?.call(),
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(34),
            ),
          ),
          child: Row(
            children: [
              Image.asset(iconPath, height: 16, width: 16),
              Spacer(),
              Text(text, style: TextStyle(color: Colors.black)),
              Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  /// 余额基本信息卡牌
  Widget _buildBaseInfoCard() {
    return Container(
      padding: EdgeInsets.only(top: 22, bottom: 12, left: 22, right: 22),
      height: 147,
      width: Get.width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: [Color(0xffF9B637), Color(0xffF26225)],
          end: AlignmentGeometry.topLeft,
          begin: AlignmentGeometry.bottomRight,
        ),
      ),
      child: DefaultTextStyle(
        style: TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text("总资产（元）"),
                Spacer(),
                // SizedBox(
                //   height: 24,
                //   width: 48,
                //   child: ElevatedButton(
                //     style: ElevatedButton.styleFrom(
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadiusGeometry.circular(22),
                //       ),
                //       backgroundColor: Colors.white.withOpacity(0.5),
                //       padding: EdgeInsets.zero,
                //       elevation: 0,
                //     ),
                //     onPressed: () {
                //       Get.toNamed("${AppRouters.user_balance}/withdrawal");
                //     },
                //     child: Text("提现", style: TextStyle(fontSize: 12)),
                //   ),
                // ),
                // SizedBox(width: 12),
                // SizedBox(
                //   height: 24,
                //   width: 48,
                //   child: ElevatedButton(
                //     style: ElevatedButton.styleFrom(
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadiusGeometry.circular(22),
                //       ),
                //       backgroundColor: Colors.white.withOpacity(0.5),
                //       padding: EdgeInsets.zero,
                //       elevation: 0,
                //     ),
                //     onPressed: () {
                //       Get.toNamed("${AppRouters.user_balance}/recharge");
                //     },
                //     child: Text("充值", style: TextStyle(fontSize: 12)),
                //   ),
                // ),
              ],
            ),
            Obx(
              () => Text(
                "${userService.user.value.nowMoney ?? '0.00'}",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
              ),
            ),
            Spacer(),
            DefaultTextStyle(
              style: TextStyle(fontSize: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("累计充值"),
                  Text(
                    " ${controller.state.recharge} 元",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Spacer(),
                  Text("累计消费"),
                  Text(
                    " ${controller.state.orderStatusSum} 元",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Spacer(),
                  Text("消费记录 >"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("我的余额", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
