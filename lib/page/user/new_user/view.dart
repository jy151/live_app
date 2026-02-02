import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/coupon.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:cached_network_image/cached_network_image.dart';





class NewUserView extends GetView<NewUserController> {
  const NewUserView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewUserController>(
      builder: (controller) {
        return ScrollFadeHeaderScaffold(
          title: '新人专享',
          appBarInitialColor: Colors.transparent,
          appBarCollapsedColor: Colors.white,
          leadingInitialColor: Colors.white,
          leadingCollapsedColor: Colors.black,
          titleInitialColor: Colors.white,
          titleCollapsedColor: Colors.black,
          actions: [
            GestureDetector(
              onTap: () {
                showNewUserRule();
              },
              child: Container(
                width: 36,
                height: 36,
                margin: EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadiusGeometry.circular(100),
                  color: Colors.white.withOpacity(0.3),
                ),
                child: const Center(
                  child: Text("规则", style: TextStyle(color: Colors.white)),
                ),
              ),
            ), 
          ],
          body: SmartRefresher( 
            controller: controller.refreshController!,
            onRefresh: () => controller.onRefresh(),
            onLoading: ()=>controller.onLoading(),
            enablePullDown: true,
            enablePullUp: true,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 头图放在 body 里面，和下面内容一起滚动
                  Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 375 / 226,
                        child: Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(Assets.images.newUser.bg.path),
                              fit: BoxFit.fitWidth,
                            ),
                          ),
                        ),
                      ),
                      // Positioned(
                      //   top: 10,
                      //   right: 16,
                      //   child: SafeArea(
                      //     child: GestureDetector(
                      //       onTap: () {
                      //         showNewUserRule();
                      //       },
                      //       child: Container(
                      //         width: 36,
                      //         height: 36,
                      //         decoration: BoxDecoration(
                      //           borderRadius: BorderRadiusGeometry.circular(100),
                      //           color: Colors.white.withOpacity(0.3),
                      //         ),
                      //         child: const Center(
                      //           child: Text(
                      //             "规则",
                      //             style: TextStyle(color: Colors.white),
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: controller.state.store_register_give_coupon.length,
                          itemBuilder: (context, index) {
                          return _buildCouponItem(controller.state.store_register_give_coupon[index]);
                        }),
                        
                        ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: controller.state.productList.length,
                          itemBuilder: (context, index) {
                          return _buildGoodsItem(index);
                        }),
                        
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //  return CustomScrollView(
  //     slivers: [
  //       SliverAppBarBuilder(
  //         barHeight: 60,
  //         pinned: true,
  //         leadingActions: [
  //               (context, expandRatio, barHeight, overlapsContent) {
  //             return SizedBox(
  //               height: barHeight,
  //               child: const BackButton(),
  //             );
  //           }
  //         ],
  //         initialContentHeight: 150,
  //         contentBuilder: (BuildContext context,
  //         double expandRatio,
  //         double contentHeight,
  //         EdgeInsets centerPadding,
  //             // ignore: avoid_positional_boolean_parameters, prefer-named-boolean-parameters, used in typedef
  //             bool overlapsContent,)=>Container(
  //           height: 300,
  //           width: Get.width,
  //           color: Colors.red,
  //         )
  //       ),
  //     ],
  //   );
  // }

  /// 构建优惠券
  Widget _buildCouponItem(item) {
    return Stack(
      children: [
        CouponItem(coupon: item,),
             Positioned(
                            right: 16,
                            top: 16,
                            child: SizedBox(
                              width: 90,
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
                                child: Text("立即领取"),
                              ),
                            ),
                          ),
      ],
    );
  }

  Widget _buildGoodsItem(int index) {
    var item = controller.state.productList[index];
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xffFF9A6E), width: 1),
        borderRadius: BorderRadiusGeometry.circular(10),
      ),
      child: Row(
        children: [
          Container(
            height: 104,
            width: 104,
            decoration: BoxDecoration(
              borderRadius: BorderRadiusGeometry.circular(10),
              image: DecorationImage(
                fit: BoxFit.fill,
                image: CachedNetworkImageProvider(
                  item['image'] ?? '',
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 104,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${item['store_name']}",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),

                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: "¥"),
                          TextSpan(
                            text: getPriceUnit(item['price'], type: 0),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 17,
                            ),
                          ),
                          TextSpan(
                            text: ".${getPriceUnit(item['price'], type: 1)}",
                          ),
                        ],
                      ),
                      style: TextStyle(color: fromCssColor("#F15D39")),
                    ),
                    Text("库存${item['stock']}件", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Spacer(),
                  Align(
                    alignment: Alignment.bottomRight,
                    child: SizedBox(
                      height: 26,
                      width: 70,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(12),
                          ),
                          elevation: 0,
                          backgroundColor: Color(0xffFF7100),
                        ),
                        onPressed: () {
                          controller.toGoodsDetail(item['product_id']);
                        },
                        child: Text("立即领取"),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  showNewUserRule() {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(16),
          height: Get.height * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [Html(data: controller.state.rule)],
            ),
          ),
        )
    );
  }
}
