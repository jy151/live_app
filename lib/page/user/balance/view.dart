import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/loading_image.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:live/page/user/balance/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BalanceView extends GetView<BalanceController> {
  const BalanceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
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
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: 12),
              Text(
                "精选好物",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 12),
              _buildGoodsList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoodsList() {
    return //商品列表
    WaterfallFlow.builder(
      //cacheExtent: 0.0,
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: 10,
      gridDelegate: SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 5.0,
        mainAxisSpacing: 5.0,
      ),
      itemBuilder: (BuildContext context, int index) {
        return Stack(
          children: [
            Container(
              padding: EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(9)),
                    ),
                    child: CachedNetworkImage(
                      progressIndicatorBuilder:
                          (
                            BuildContext context,
                            String url,
                            DownloadProgress progress,
                          ) =>
                              LoadingImage(width: double.infinity, height: 100),
                      imageUrl: index % 2 == 0
                          ? "https://picsum.photos/200/100?random=${DateTime.now().millisecondsSinceEpoch}"
                          : "https://picsum.photos/200/300.jpg",
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                  SizedBox(height: 2),
                  Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                      color: fromCssColor("#59CE32"),
                    ),
                    child: Text(
                      "新品",
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  SizedBox(height: 2),

                  Text(
                    "韩国X-5夹心巧克力代餐能量棒原味144g糖果送123123123123123",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: fromCssColor("#FFEEE4"),
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                        child: Text(
                          "热卖单品",
                          style: TextStyle(
                            fontSize: 10,
                            color: fromCssColor("#F77924"),
                          ),
                        ),
                      ),
                      SizedBox(width: 4),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: fromCssColor("#FFEEE4"),
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                        child: Text(
                          "热卖单品",
                          style: TextStyle(
                            fontSize: 10,
                            color: fromCssColor("#F77924"),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: "折后价"),
                        TextSpan(
                          text: "¥ 17.55",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                        ),
                      ],
                    ),
                    style: TextStyle(color: fromCssColor("#F15D39")),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 8,
              right: 9,
              child: Image.asset(
                Assets.images.common.car.path,
                width: 28,
                height: 28,
              ),
            ),
          ],
        );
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
                SizedBox(
                  height: 24,
                  width: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(22),
                      ),
                      backgroundColor: Colors.white.withOpacity(0.5),
                      padding: EdgeInsets.zero,
                      elevation: 0,
                    ),
                    onPressed: () {
                      Get.toNamed("${AppRouters.user_balance}/withdrawal");
                    },
                    child: Text("提现", style: TextStyle(fontSize: 12)),
                  ),
                ),
                SizedBox(width: 12),
                SizedBox(
                  height: 24,
                  width: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(22),
                      ),
                      backgroundColor: Colors.white.withOpacity(0.5),
                      padding: EdgeInsets.zero,
                      elevation: 0,
                    ),
                    onPressed: () {
                      Get.toNamed("${AppRouters.user_balance}/recharge");
                    },
                    child: Text("充值", style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
            Text(
              "230.00",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
            ),
            Spacer(),
            DefaultTextStyle(
              style: TextStyle(fontSize: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("累计充值"),
                  Text(
                    " 830.83",
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Spacer(),
                  Text("累计消费"),
                  Text(
                    " 830.83",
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
