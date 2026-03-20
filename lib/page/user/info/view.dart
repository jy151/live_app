import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/page/setting/controller.dart';
import 'package:live/page/user/info/controller.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SettingInfoView extends GetView<SettingInfoController> {
  final UserService userService = Get.find();
  SettingInfoView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingInfoController>(
      builder: (controller) {
        return Stack(
          children: [
            Scaffold(
              backgroundColor: Colors.white,
              appBar: _buildAppBar(),
              body: SizedBox(
                width: Get.width,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 12),
                      GetBuilder<SettingInfoController>(
                        builder: (context) {
                          return Stack(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  _showAvatarPicker();
                                },
                                child: CircleAvatar(
                                  radius: 50,
                                  backgroundImage: CachedNetworkImageProvider(
                                    controller.state.avatar,
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Image.asset(
                                  Assets.images.common.edit2.path,
                                  width: 32,
                                  height: 32,
                                ),
                              ),
                            ],
                          );
                        }
                      ),
                      Obx(
                        () => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            children: [
                              _buildInput(
                                label: "昵称",
                                defaultValue: userService.user.value.nickname,
                                onChanged: (value) => controller.state.nickname = value,
                              ),
                              _buildInput(
                                label: "手机号",
                                readOnly: true,
                                defaultValue: controller.state.phone,
                                onTap: () {
                                  Get.toNamed(AppRouters.user_bind_phone);
                                },
                                suffix: Icon(
                                  Icons.chevron_right,
                                  size: 32,
                                  color: Colors.grey,
                                ),
                              ),
                              // _buildInput(
                              //   label: "地区",
                              //   suffix: Icon(
                              //     Icons.chevron_right,
                              //     size: 32,
                              //     color: Colors.grey,
                              //   ),
                              // ),
                              _buildInput(
                                label: " ID",
                                defaultValue:
                                    userService.user.value.uid?.toString() ?? '暂无ID',
                                readOnly: true,
                              ),
                              _buildInput(
                                label: "所属门店",
                                readOnly: true,
                                defaultValue:
                                    userService.user.value.storeName?.isEmpty ?? true
                                    ? '暂无门店'
                                    : userService.user.value.storeName,
                              ),
                              _buildInput(
                                label: "微信授权",
                                defaultValue:  '暂无微信授权',
                                suffix: Icon(
                                  Icons.chevron_right,
                                  size: 32,
                                  color: Colors.grey,
                                ),
                                readOnly: true,
                                onTap: () {
                                  controller.wxAuth();
                                },
                              ),
                              _buildInput(
                                label: "账号注销",
                                defaultValue: "注销后无法恢复",
                                suffix: Icon(
                                  Icons.chevron_right,
                                  size: 32,
                                  color: Colors.grey,
                                ),
                                readOnly: true,
                                onTap: () {
                                  Get.toNamed("${Get.currentRoute}/cancel_account");
                                },
                              ),
                              SizedBox(height: 32),
                              SizedBox(
                                width: Get.width,
                                height: 54,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10), // 圆角大小
                                    ),
                                    backgroundColor: Color.fromRGBO(198, 101, 24, 1),
                                    shadowColor: WidgetStateColor.transparent,
                                  ),
                                  onPressed: controller.save,
                                  child: Text(
                                    "保存修改",
                                    style: TextStyle(fontSize: 18, color: Colors.white),
                                  ),
                                ),
                              ),
                              SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Builder(
                  builder: (context) {
                    if (!controller.state.isPermissionIng) {
                      return SizedBox.shrink();
                    }
                    return GlassContainer(
                      height: Get.height,
                      width: Get.width,
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(0),
                      borderColor: Colors.transparent,
                      borderWidth: 0,
                    );
                  }
              ),
            ),
          ],
        );
      }
    );
  }

  _showAvatarPicker() {
    showDialog(
      context: Get.context!,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 48.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '头像更换',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                Divider(height: 24, thickness: 1, color: Color(0xFFF2F3F5)),
                // 拍照
                InkWell(
                  onTap: () {
                    controller.pickAvatarFromCamera();
                  },
                  child: Container(
                    height: 54,
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Icon(Icons.photo_camera, color: Colors.black, size: 24),
                        SizedBox(width: 16),
                        Text(
                          '拍照',
                          style: TextStyle(fontSize: 16, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),
                // 相册
                InkWell(
                  onTap: () {
                    controller.pickAvatarFromGallery();
                  },
                  child: Container(
                    height: 54,
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Icon(Icons.folder_open, color: Colors.black, size: 24),
                        SizedBox(width: 16),
                        Text(
                          '从手机相册选择',
                          style: TextStyle(fontSize: 16, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ),
                // 取消
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    height: 54,
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Color(0xFFE14241), size: 24),
                        SizedBox(width: 16),
                        Text(
                          '取消',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFFE14241),
                          ),
                        ),
                      ],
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

  Widget _buildInput({
    required String label,
    String? defaultValue,
    Widget? suffix,
    bool readOnly = false,
    Function? onTap,
    Function? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16),
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xff78828A),
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 53,
          decoration: BoxDecoration(
            border: Border.all(color: Color(0xFFF7B830)),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            children: [
              Expanded(
                child: Center(
                  child: TextField(
                    controller: TextEditingController(text: defaultValue),
                    onTap: () => onTap?.call(),
                    onChanged: (value) => onChanged?.call(value),
                    readOnly: readOnly,
                    style: TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
              ),
              suffix ?? Container(),
              SizedBox(width: 16),
            ],
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('个人信息', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
