import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/page/user/member/controller.dart';
import 'package:live/wigets/goods.dart';
import 'package:waterfall_flow/waterfall_flow.dart';

class MemberView extends GetView<MemberController> {
  const MemberView({super.key});

  @override
  Widget build(BuildContext context) {
    return  Scaffold(

      body: SingleChildScrollView(
        child: Column(children: [
          Container(),
          AspectRatio(aspectRatio: 1,
          child: Swiper(itemCount: 2)),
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
              return GoodsItem();

            },
          ),
        ],),
      ),
    );
  }
}
