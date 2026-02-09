import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/setting/message/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MessageView extends GetView<MessageController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<MessageController>(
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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Builder(
                    //   builder: (context) {
                    //     if (controller.state.system.isEmpty) {
                    //       return SizedBox.shrink();
                    //     }
                    //     return Padding(
                    //       padding: const EdgeInsets.symmetric(vertical: 8),
                    //       child: Row(
                    //         children: [
                    //           Assets.images.message.common.image(
                    //             width: 56,
                    //             height: 56,
                    //           ),
                    //           SizedBox(width: 16),
                    //           Expanded(
                    //             child: Column(
                    //               crossAxisAlignment: .start,
                    //               children: [
                    //                 Text(
                    //                   controller.state.system['title'] ?? '',
                    //                   style: TextStyle(
                    //                     fontSize: 16,
                    //                     fontWeight: FontWeight.w500,
                    //                   ),
                    //                 ),
                    //                 Text(
                    //                   overflow: TextOverflow.ellipsis,
                    //                   maxLines: 1,
                    //                   controller.state.system['content'] ?? '',
                    //                   style: TextStyle(
                    //                     fontSize: 12,
                    //                     color: Colors.grey,
                    //                     fontWeight: FontWeight.w300,
                    //                   ),
                    //                 ),
                    //               ],
                    //             ),
                    //           ),
                    //           Spacer(),
                    //           Column(
                    //             children: [
                    //               Text(
                    //                 controller.state.system['ad_time'] ?? '',
                    //                 style: TextStyle(
                    //                   fontSize: 12,
                    //                   color: Colors.grey,
                    //                   fontWeight: FontWeight.w300,
                    //                 ),
                    //               ),
                    //               SizedBox(height: 4),
                    //               Builder(
                    //                 builder: (context) {
                    //                   if (controller.state.system['look'] == 0) {
                    //                     return SizedBox.shrink();
                    //                   }
                    //                   return Container(
                    //                     width: 24,
                    //                     height: 24,
                    //                     decoration: BoxDecoration(
                    //                       color: fromCssColor("#F7B830"),
                    //                       borderRadius: BorderRadius.circular(100),
                    //                     ),
                    //                     child: Center(
                    //                       child: Text(
                    //                         "${controller.state.system['look'] ?? 0}",
                    //                         style: TextStyle(
                    //                           fontSize: 12,
                    //                           color: Colors.white,
                    //                           fontWeight: FontWeight.w300,
                    //                         ),
                    //                       ),
                    //                     ),
                    //                   );
                    //                 }
                    //               ),
                    //             ],
                    //           ),
                    //         ],
                    //       ),
                    //     ); 
                    //   }
                    // ),
                    Builder(
                      builder: (context) { 
                        if (controller.state.list.isEmpty) {
                          return SizedBox.shrink();
                        }
                        return ListView.builder(
                          physics: AlwaysScrollableScrollPhysics(),
                          shrinkWrap: true,
                          padding: EdgeInsets.zero,
                          itemCount: controller.state.list.length,
                          itemBuilder: (context, index) {
                            var item = controller.state.list[index];
                            return GestureDetector(
                              onTap: () {
                                controller.toChat(item);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    // Assets.images.message.sys.image(
                                    //   width: 56,
                                    //   height: 56,
                                    // ),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(100),
                                      child: CachedNetworkImage(
                                        imageUrl: item['avatar'] ?? '',
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => SizedBox.shrink(),
                                        errorWidget: (context, url, error) => SizedBox.shrink(),
                                      ),
                                    ),
                                    SizedBox(width: 16),
                                    Column(
                                      crossAxisAlignment: .start,
                                      children: [
                                        Text(
                                          item['nickname'] ?? '',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Text(
                                          item['message'] ?? '',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Spacer(),
                                    Column(
                                      children: [
                                        Text(
                                          item['ad_time'] ?? '',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                            fontWeight: FontWeight.w300,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        // Container(
                                        //   width: 24,
                                        //   height: 24,
                                        //   decoration: BoxDecoration(
                                        //     color: fromCssColor("#F7B830"),
                                        //     borderRadius: BorderRadius.circular(100),
                                        //   ),
                                        //   child: Center(
                                        //     child: Text(
                                        //       "${item['look'] ?? 0}",
                                        //       style: TextStyle(
                                        //         fontSize: 12,
                                        //         color: Colors.white,
                                        //         fontWeight: FontWeight.w300,
                                        //       ),
                                        //     ),
                                        //   ),
                                        // ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }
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

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('消息中心', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
