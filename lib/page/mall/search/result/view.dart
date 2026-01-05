import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/goods.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/search_input.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/mall/search/result/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SearchResultView extends GetView<SearchResultController> {
  const SearchResultView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SearchResultController>(
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 0.45,
              colors: [
                Color.fromRGBO(249, 222, 175, 1),
                Color.fromRGBO(250, 246, 239, 1),
              ],
              stops: [0.2, 1.0],
              tileMode: TileMode.clamp,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      SafeArea(
                        bottom: false,
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 16,
                              ),
                              onPressed: () => Get.back(),
                            ),
                            Expanded(
                              child: SearchInput(
                                initialValue: controller.state.keyword,
                                hintText: "搜索商品",
                                readOnly: true,
                                borderColor: Colors.transparent,
                                backgroundColor: Colors.white,
                                tap: controller.search,
                              ),
                            ),
                            // TextButton(onPressed: (){
                            //
                            // }, child: Text("搜索",style: TextStyle(color: Colors.black),))
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color(0xfff6f6f6),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: //商品列表
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: SmartRefresher(
                        controller: controller.refreshController,
                        onRefresh: controller.onRefresh,
                        onLoading: controller.onLoading,
                        enablePullDown: true,
                        enablePullUp: true,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Builder(
                                builder: (context) {
                                  if (controller.state.result.isEmpty) {
                                    return Column(
                                      children: [
                                        Assets.images.search.empty.image(
                                          width: 200,
                                          height: 200,
                                        ),
                                        Text("暂无您搜索的内容，我们会尽力去完善"),
                                      ],
                                    );
                                  }
                                  return WaterfallFlow.builder(
                                    physics: NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    //cacheExtent: 0.0,
                                    padding: EdgeInsets.zero,
                                    itemCount: controller.state.result.length,
                                    gridDelegate:
                                        SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          crossAxisSpacing: 5.0,
                                          mainAxisSpacing: 5.0,
                                        ),
                                    itemBuilder: (BuildContext context, int index) {
                                      return GoodsItem(
                                        item: controller.state.result[index],
                                      );
                                      // return Stack(
                                      //   children: [
                                      //     Container(
                                      //       padding: EdgeInsets.all(9),
                                      //       decoration: BoxDecoration(
                                      //         color: Colors.white,
                                      //         borderRadius: BorderRadius.all(
                                      //           Radius.circular(9),
                                      //         ),
                                      //       ),
                                      //       child: Column(
                                      //         crossAxisAlignment: CrossAxisAlignment.start,
                                      //         children: [
                                      //           SizedBox(height: 10),
                                      //           Container(
                                      //             width: double.infinity,
                                      //             clipBehavior: Clip.hardEdge,
                                      //             decoration: BoxDecoration(
                                      //               borderRadius: BorderRadius.all(
                                      //                 Radius.circular(9),
                                      //               ),
                                      //             ),
                                      //             child: CachedNetworkImage(
                                      //               imageUrl: index % 2 == 0
                                      //                   ? "https://picsum.photos/100/100?random=1"
                                      //                   : "https://picsum.photos/200/300.jpg",
                                      //               fit: BoxFit.fitWidth,
                                      //             ),
                                      //           ),
                                      //           SizedBox(height: 2),
                                      //           Container(
                                      //             padding: EdgeInsets.all(2),
                                      //             decoration: BoxDecoration(
                                      //               borderRadius: BorderRadius.all(
                                      //                 Radius.circular(2),
                                      //               ),
                                      //               color: fromCssColor("#59CE32"),
                                      //             ),
                                      //             child: Text(
                                      //               "新品",
                                      //               style: TextStyle(
                                      //                 color: Colors.white,
                                      //                 fontSize: 12,
                                      //               ),
                                      //             ),
                                      //           ),
                                      //           SizedBox(height: 2),

                                      //           Text(
                                      //             "韩国X-5夹心巧克力代餐能量棒原味144g糖果送123123123123123",
                                      //             maxLines: 2,
                                      //             overflow: TextOverflow.ellipsis,
                                      //           ),
                                      //           SizedBox(height: 16),
                                      //           Row(
                                      //             children: [
                                      //               Container(
                                      //                 padding: EdgeInsets.symmetric(
                                      //                   horizontal: 8,
                                      //                   vertical: 2,
                                      //                 ),
                                      //                 decoration: BoxDecoration(
                                      //                   color: fromCssColor("#FFEEE4"),
                                      //                   borderRadius: BorderRadius.all(
                                      //                     Radius.circular(2),
                                      //                   ),
                                      //                 ),
                                      //                 child: Text(
                                      //                   "热卖单品",
                                      //                   style: TextStyle(
                                      //                     fontSize: 10,
                                      //                     color: fromCssColor("#F77924"),
                                      //                   ),
                                      //                 ),
                                      //               ),
                                      //               SizedBox(width: 4),
                                      //               Container(
                                      //                 padding: EdgeInsets.symmetric(
                                      //                   horizontal: 8,
                                      //                   vertical: 2,
                                      //                 ),
                                      //                 decoration: BoxDecoration(
                                      //                   color: fromCssColor("#FFEEE4"),
                                      //                   borderRadius: BorderRadius.all(
                                      //                     Radius.circular(2),
                                      //                   ),
                                      //                 ),
                                      //                 child: Text(
                                      //                   "热卖单品",
                                      //                   style: TextStyle(
                                      //                     fontSize: 10,
                                      //                     color: fromCssColor("#F77924"),
                                      //                   ),
                                      //                 ),
                                      //               ),
                                      //             ],
                                      //           ),
                                      //           SizedBox(height: 16),
                                      //           Text.rich(
                                      //             TextSpan(
                                      //               children: [
                                      //                 TextSpan(text: "折后价"),
                                      //                 TextSpan(
                                      //                   text: "¥ 17.55",
                                      //                   style: TextStyle(
                                      //                     fontWeight: FontWeight.w600,
                                      //                     fontSize: 20,
                                      //                   ),
                                      //                 ),
                                      //               ],
                                      //             ),
                                      //             style: TextStyle(
                                      //               color: fromCssColor("#F15D39"),
                                      //             ),
                                      //           ),
                                      //         ],
                                      //       ),
                                      //     ),
                                      //     Positioned(
                                      //       bottom: 8,
                                      //       right: 9,
                                      //       child: Image.asset(
                                      //         Assets.images.common.car.path,
                                      //         width: 28,
                                      //         height: 28,
                                      //       ),
                                      //     ),
                                      //   ],
                                      // );
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
