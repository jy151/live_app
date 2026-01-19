import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:cached_network_image/cached_network_image.dart';




class LivePlayMicroView extends GetView<LivePlayMicroController> {

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LivePlayMicroController>(
      builder: (controller) {
        return Container(
          padding: EdgeInsets.all(16),
          height: Get.height * 0.7,
          width: Get.width,
          color: Color(0xff16162E),
          child:DefaultTextStyle(
            style: TextStyle(color: Colors.white),
            child: Column(
             crossAxisAlignment: .start,
              children: [
                Row(
                  children: [
                    Text('已申请连线，${controller.state.list.length}人同时在等', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Spacer(),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Assets.images.live.close.image(width: 20, height: 20)),
                  ],
                ),
                SizedBox(height: 16),
                Expanded(child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: controller.state.list.length,
                  itemBuilder: (context, index) {
                    var item = controller.state.list[index];
                    return Row(
                      children: [
                        Text("${index + 1}"),
                        SizedBox(width: 10),
                        ClipRRect(borderRadius: BorderRadius.circular(100), child:CachedNetworkImage(
                          errorWidget: (context, url, error) => Errorimage(),
                          
                          imageUrl: controller.state.list[index]['avatar'], width: 40, height: 40)),
                        SizedBox(width: 10),
                        Text(controller.state.list[index]['username']),
                        Spacer(),
                        //同意上麦
                      Builder(
                        builder: (context) {
                          if(controller.state.linkMicUserList.contains(item['userId'])) {
                            if(item['loading'] == 1) {
                              Container(
                              width: 66,
                              height: 25,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(23),
                                border: Border.all(
                                  color: Color(0xFFFE245F),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '等待上麦',
                                style: TextStyle(
                                  color: Color(0xFFFE245F),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                            }
                          return GestureDetector(
                            onTap: () {
                              controller.cancelLinkMic(item['userId']);
                            },
                            child: Container(
                              width: 66,
                              height: 25,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(23),
                                border: Border.all(
                                  color: Color(0xFFFE245F),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                '取消连麦',
                                style: TextStyle(
                                  color: Color(0xFFFE245F),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                          }
                          return GestureDetector(
                            onTap: () {
                              controller.agreeLinkMic(item['userId'],item);
                            },
                            child: Container(
                              width: 66,
                              height: 25,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Color(0xFFFE245F),
                                borderRadius: BorderRadius.circular(23),
                              ),
                              child: Text(
                                '同意上麦',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        }
                      ),
                      ],
                    );
                  },
                )),
                
              ],
            ),
          )
        );
      }
    );
  }
}