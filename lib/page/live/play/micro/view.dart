import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:cached_network_image/cached_network_image.dart';




class LivePlayMicroView extends GetView<LivePlayMicroController> {

  /// 禁言回调
  Function(dynamic,dynamic) mute;

  

  LivePlayMicroView({super.key,required this.mute});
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
                TextField(
                  style: TextStyle(color: Colors.white),
               
                  onSubmitted: (value) {
             
                    controller.getList();
                  },
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: '请输入关键词',
                    hintStyle: TextStyle(color: Colors.white),
                  ),
                ),
                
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
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Text("${index + 1}"),
                          SizedBox(width: 10),
                          ClipRRect(borderRadius: BorderRadius.circular(100), child:CachedNetworkImage(
                            errorWidget: (context, url, error) => Errorimage(),
                            fit: BoxFit.cover,
                            
                            imageUrl: controller.state.list[index]['avatar'], width: 40, height: 40)),
                          SizedBox(width: 10),
                          Text(controller.state.list[index]['nickname'] ?? ''),
                          Spacer(),
                            Builder(
                          builder: (context) {
                            if (item['is_mute'] == 1) {
                                return GestureDetector(
                              onTap: () async {
                              
                              await mute(0,item['uid']);
                              await controller.unmuteUser(item);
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
                                  '解除禁言',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                            }
                                         
                            return GestureDetector(
                              onTap: () async {

                               await mute(1,item['uid']);
                               
                               await controller.muteUser(item);
                                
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
                                  '禁言',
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
                        SizedBox(width: 10,),
                          //同意上麦
                        Builder(
                          builder: (context) {
                            if (controller.state.linkMicUserList.contains(controller.state.list[index]['uid'].toString())) {
                                return GestureDetector(
                              onTap: () {
                               controller.cancelLinkMic(controller.state.list[index]['uid']);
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
                                  '取消连麦',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                            }
                            return GestureDetector(
                              onTap: () {
                                controller.sendMessage(controller.state.list[index]['uid']);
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
                                  '邀请上麦',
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
                      ),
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