import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:cached_network_image/cached_network_image.dart';



class LivePlayMicroView extends GetView<LivePlayMicroController> {
  /// 禁言回调
  Function(dynamic, dynamic) mute;

  /// 要请上麦
  Function(dynamic) invitationUser;

  /// 断开连麦
  Function(dynamic) releaseUser;

  LivePlayMicroView({
    super.key,
    required this.mute,
    required this.invitationUser,
    required this.releaseUser,
  });
  @override
  Widget build(BuildContext context) {
    return GetBuilder<LivePlayMicroController>(
      builder: (controller) {
        return Container(
          padding: EdgeInsets.all(16),
          height: Get.height * 0.7,
          width: Get.width,
          color: Color(0xff16162E),
          child: DefaultTextStyle(
            style: TextStyle(color: Colors.white),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                // TextField(
                //   style: TextStyle(color: Colors.white),

                //   onSubmitted: (value) {
                //     controller.state.keyword = value;
                //     controller.getList();
                //   },
                //   decoration: InputDecoration(
                //     border: InputBorder.none,
                //     hintText: '请输入关键词',
                //     hintStyle: TextStyle(color: Colors.white),
                //   ),
                // ),

                Row(
                  children: [
                    Text(
                      '在线人数 - ${controller.state.list.length}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Assets.images.live.close.image(
                        width: 20,
                        height: 20,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Expanded(
                  child: SmartRefresher(
                    controller: controller.refreshController,
                    enablePullDown: false,
                    enablePullUp: true,
                  
                    onLoading: () async {
                      
                      await controller.getList();
                    },
                
                    child: ListView.builder(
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
                              ClipRRect(
                                borderRadius: BorderRadius.circular(100),
                                child: CachedNetworkImage(
                                  errorWidget: (context, url, error) =>
                                      Errorimage(),
                                  fit: BoxFit.cover,
                    
                                  imageUrl:
                                      controller.state.list[index]['Avatar'],
                                  width: 40,
                                  height: 40,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                controller.state.list[index]['NickName'] ?? '',
                              ),
                              Spacer(),
                              Builder(
                                builder: (context) {
                                  if (item['is_mute'] == 1) {
                                    return GestureDetector(
                                      onTap: () async {
                      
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
                                },
                              ),

                              SizedBox(width: 10),
                              // //同意上麦
                              // Obx(
                              //   () {
                              //     var isInvitation = controller.state.remoteUser
                              //         .contains(item['Member_Account']);
                              //     return GestureDetector(
                              //       onTap: () {
                              //         if (isInvitation) {
                              //           releaseUser.call(item);
                              //           EasyLoading.showSuccess("断开连麦成功");
                              //         } else {
                              //           invitationUser.call(item);
                              //           EasyLoading.showSuccess("邀请上麦成功");
                              //         }
                              //       },
                              //       child: Container(
                              //         width: 66,
                              //         height: 25,
                              //         alignment: Alignment.center,
                              //         decoration: BoxDecoration(
                              //           color: Color(0xFFFE245F),
                              //           borderRadius: BorderRadius.circular(23),
                              //         ),
                              //         child: Text(
                              //           isInvitation ? "断开连麦" : '邀请上麦',
                              //           style: TextStyle(
                              //             color: Colors.white,
                              //             fontSize: 14,
                              //             fontWeight: FontWeight.bold,
                              //           ),
                              //         ),
                              //       ),
                              //     );
                              //   },
                              // ),
                            ],
                          ),
                        );
                      },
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
