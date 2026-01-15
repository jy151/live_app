import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/page/setting/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SettingView extends GetView<SettingController> {
  SettingView({super.key});
  final UserService userService = Get.find();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff4f4f4),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              InkWell(
                onTap: () {
                  Get.toNamed(AppRouters.user_info);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white),
                  child: Obx(() {
                    var user = userService.user.value;
                    return Row(
                      children: [
                        CircleAvatar(
                          radius: 33,
                          backgroundImage: CachedNetworkImageProvider(
                            user.avatar ?? "",
                          ),
                        ),
                        SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.nickname ?? "暂无昵称",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              user.phone ?? "暂无手机号",
                              style: TextStyle(color: Colors.grey),
                            ),
                            SizedBox(height: 5),
                            Text(
                              "ID：${user.uid?.toString() ?? "暂无ID"}",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                        Spacer(),
                        Icon(
                          Icons.keyboard_arrow_right,
                          size: 30,
                          color: Colors.grey,
                        ),
                      ],
                    );
                  }),
                ),
              ),
              SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(color: Colors.white),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => controller.toPrivacyPolicy('user'),
                      child: _buildSettingItem("用户协议"),
                    ),
                    _buildDivider(),
                    GestureDetector(
                      onTap: () => controller.toPrivacyPolicy('privacy'),
                      child: _buildSettingItem("隐私协议"),
                    ),
                    _buildDivider(),
                    GestureDetector(
                      onTap: () => controller.toPrivacyPolicy('cancel'),
                      child: _buildSettingItem("注销协议"),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(color: Colors.white),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(AppRouters.setting_about);
                      },
                      child: _buildSettingItem("关于望驼"),
                    ),

                    _buildDivider(),
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(AppRouters.setting_update_password);
                      },
                      child: _buildSettingItem("修改登录密码"),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              GestureDetector(
                onTap: () => controller.logout(),
                child: Container(
                  decoration: BoxDecoration(color: Colors.white),
                  child: Column(children: [_buildSettingItem("退出登录")]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Container _buildSettingItem(String title) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Spacer(),
              Icon(Icons.keyboard_arrow_right, size: 30, color: Colors.grey),
            ],
          ),
        ],
      ),
    );
  }

  Container _buildDivider() {
    return Container(
      width: Get.width,
      height: 1,
      color: Colors.grey.withOpacity(0.2),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      elevation: 0,
      title: Text('设置', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
