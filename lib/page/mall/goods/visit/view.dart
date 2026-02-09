import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/goods.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/loading_image.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';



class VisitView extends GetView<VisitController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: GetBuilder<VisitController>(
        builder: (controller) {
          return SmartRefresher(
            enablePullDown: true,
            enablePullUp: true,
            controller: controller.refreshController,
            onRefresh: controller.onRefresh,
            onLoading: controller.onLoadMore,
            child: WaterfallFlow.builder(
              //cacheExtent: 0.0,
              padding: EdgeInsets.zero,

              itemCount: controller.list.length,
              gridDelegate: SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 5.0,
                mainAxisSpacing: 5.0,
              ),
              itemBuilder: (BuildContext context, int index) {
                var item = controller.list[index];
                return Stack(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(
                          AppRouters.mall_goods_detail,
                          arguments: {'id': item['product_id']},
                        );
                    
                      },
                      child: Container(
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
                                progressIndicatorBuilder:
                                    (
                                      BuildContext context,
                                      String url,
                                      DownloadProgress progress,
                                    ) => LoadingImage(
                                      width: double.infinity, 
                                      height: 100,
                                    ), 
                                errorWidget: (context, url, error) =>
                                    Errorimage(),
                                imageUrl: item['image'] ?? "",
                                fit: BoxFit.fitWidth,
                              ),
                            ),
                            // SizedBox(height: 2),
                            // Container(
                            //   padding: EdgeInsets.all(2),
                            //   decoration: BoxDecoration(
                            //     borderRadius: BorderRadius.all(Radius.circular(2)),
                            //     color: fromCssColor("#59CE32"),
                            //   ),
                            //   child: Text(
                            //     "新品",
                            //     style: TextStyle(color: Colors.white, fontSize: 12),
                            //   ),
                            // ),
                            SizedBox(height: 2),

                            Text(
                              "${item['store_name']}",
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),

                            Builder(
                              builder: (context) {
                                if (item['store_label']?.isEmpty ?? true) {
                                  return SizedBox.shrink();
                                }
                                return Column(
                                  children: [
                                    SizedBox(height: 8),
                                    SizedBox(
                                      height: 20,
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount:
                                            item['store_label']?.length ?? 0,
                                        itemBuilder: (context, index) {
                                          var label =
                                              item['store_label'][index];

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              right: 3,
                                            ),
                                            child: GoodsTag(
                                              text: label['label_name'] ?? "",
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            SizedBox(height: 8),
                            Text.rich(
                              TextSpan(
                                children: [
                                  // TextSpan(text: "折后价 "),
                                  TextSpan(
                                    text: "¥ ${item['product_price']}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18,
                                    ),
                                  ),
                                ], 
                              ), 
                              style: TextStyle(color: fromCssColor("#F15D39")),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      elevation: 0,
      title: Text('浏览记录', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
