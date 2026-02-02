import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:live/page/mall/tabs/user/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class CommentsView extends GetView<CommentsController> {
  CommentsView({super.key});
  final UserService userService = Get.find<UserService>();

  @override
  Widget build(BuildContext context) {
    return KeyboardDismissOnTap(
      child: Scaffold(
        resizeToAvoidBottomInset: false, // 默认就是 true
        backgroundColor: Color(0xfff9f9f9),
        appBar: _buildAppBar(),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.only(left: 24, top: 24, bottom: 27),
                decoration: BoxDecoration(color: Colors.white),
                child: Obx(
                  () => Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 33,
                            backgroundImage: CachedNetworkImageProvider(
                              userService.user.value.avatar ?? '',
                            ),
                          ),
                          SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "用户名：${userService.user.value.nickname ?? ''}",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "手机号：${userService.user.value.phone ?? ''}",
                                style: TextStyle(color: Color(0xff999999)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12),
              Container(
                color: Colors.white,
                height: 144,
                padding: EdgeInsets.all(12),
                child: TextField(
                  onChanged: (value) => controller.state.content = value,
                  maxLines: 4,
                  style: TextStyle(color: Color(0xff999999)),
                  decoration: InputDecoration(
                    hintText: "请输入您要反馈的问题",
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              SizedBox(height: 12),
              // Row(
              //   children: [
              //     AppCheckbox(value: true),
              //     SizedBox(width: 4),
              //     Text("匿名评价", style: TextStyle(color: Color(0xff666666))),
              //   ],
              // ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: Get.width,
                  height: 40,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10), // 圆角大小
                      ),
                      backgroundColor: Color.fromRGBO(198, 101, 24, 1),
                      shadowColor: WidgetStateColor.transparent,
                    ),
                    onPressed: () => controller.feedback(),
                    child: Text(
                      "提交",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: GetBuilder<CommentsController>(
        builder: (controller) {
          return Text(
            controller.title ?? "意见管理",
            style: TextStyle(color: Colors.black),
          );
        },
      ),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
