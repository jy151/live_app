import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/user/balance/controller.dart';
import 'package:waterfall_flow/waterfall_flow.dart';

class BalanceView extends GetView<BalanceController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildBaseInfoCard(),
              SizedBox(height: 12),
              Row(
                children: [_buildButton(
                  text: "消费记录",
                  iconPath: Assets.images.balance.consumption.path
                ), SizedBox(width: 12), _buildButton(           text: "收益记录",
                    iconPath: Assets.images.balance.more.path)],
              ),
              SizedBox(height: 12),
              SizedBox(height: 11),
              //商品列表
              WaterfallFlow.builder(
                //cacheExtent: 0.0,
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: 10,
                gridDelegate:
                SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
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
                                borderRadius: BorderRadius.all(
                                  Radius.circular(9),
                                ),
                              ),
                              child: CachedNetworkImage(
                                imageUrl: index % 2 == 0
                                    ? "https://picsum.photos/100/100?random=1"
                                    : "https://picsum.photos/200/300.jpg",
                                fit: BoxFit.fitWidth,
                              ),
                            ),
                            SizedBox(height: 2),
                            Container(
                              padding: EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(2),
                                ),
                                color: fromCssColor("#59CE32"),
                              ),
                              child: Text(
                                "新品",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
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
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(2),
                                    ),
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
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(2),
                                    ),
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
                                  TextSpan(text: "¥ 17.55",style: TextStyle(fontWeight: FontWeight.w600,fontSize: 20)),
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
                          child: Image.asset(Assets.images.common.car.path,width: 28,height: 28,)
                      )
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton({required String iconPath,required String text}) {
    return Expanded(
      child: SizedBox(
        height: 34,
        child: OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(34),
            ),
          ),
          child: Row(
            children: [
              Image.asset(iconPath,height: 16,width: 16,),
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
                    onPressed: () {},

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
                    onPressed: () {},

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
                  Text("消费记录"),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Colors.white,
                    applyTextScaling: false,
                  ),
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
