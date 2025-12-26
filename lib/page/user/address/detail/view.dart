import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/wigets/address.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

class AddressDetailView extends GetView<AddressDetailController> {
  const AddressDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return KeyboardDismissOnTap(
      child: Scaffold(
        appBar: _buildAppBar(),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: GetBuilder<AddressDetailController>(
              builder: (controller) {
                return Column(
                  children: [
                    // _buildIdentifyAddressInput(),
                    SizedBox(height: 10),
                    _buildBaseInput(
                      label: "收货人：",
                      hitText: "请输入收货人姓名",
                      text: controller.state.real_name,
                      onChanged: (value) {
                        controller.state.real_name = value;
                      },
                    ),
                    _buildBaseInput(
                      label: "联系手机：",
                      hitText: "请填写联系人手机号",
                      text: controller.state.phone,
                      onChanged: (value) {
                        controller.state.phone = value;
                      },
                    ),
                    GetBuilder<AddressDetailController>(
                      builder: (controller) {
                        return _buildBaseInput(
                          label: "地区：",
                          hitText: '请选择地区',
                          readOnly: true,
                          fieldKey: 'address_field',
                          text: controller.state.address?.fullAddress,
                          suffix: Icon(Icons.chevron_right, color: Colors.grey),
                          onTap: () async {
                            final result = await showCitySelect(
                              context,
                              initialProvinceName:
                                  controller.state.address?.province,
                              initialCityName: controller.state.address?.city,
                              initialDistrictName:
                                  controller.state.address?.district,
                              initialStreetName:
                                  controller.state.address?.street,
                              onConfirm: (result) {
                                controller.updateSelectedAddress(result);
                              },
                            );
                            if (result != null) {
                              controller.updateSelectedAddress(result);
                            }
                          },
                        );
                      },
                    ),
                    SizedBox(height: 12),
                    _buildDetailAddressInput(
                      text: controller.state.detail,
                      onChanged: (value) {
                        controller.state.detail = value;
                      },
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Text("设为默认地址："),
                        Spacer(),
                        GetBuilder<AddressDetailController>(
                          builder: (controller) {
                            return SizedBox(
                              height: 24,
                              child: CupertinoSwitch(
                                value: controller.state.isDefault != 0,
                                onChanged: (value) =>
                                    controller.changeIsDefault(value),
                                activeTrackColor: Color(0xffFE6F09),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    SizedBox(height: 90),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16),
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
                        onPressed: () => controller.saveAddress(),
                        child: Text(
                          "保存",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  ///识别输入矿
  Widget _buildIdentifyAddressInput() {
    return Container(
      height: 121,
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0xffFE6F09)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Image.asset(
                Assets.images.address.detail.text.path,
                height: 16,
                width: 16,
              ),
              SizedBox(width: 8),
              Text("智能识别", style: TextStyle(fontSize: 12)),
            ],
          ),
          SizedBox(height: 9),
          Expanded(
            child: TextField(
              maxLines: 4,
              style: TextStyle(fontSize: 12),
              decoration: InputDecoration(
                contentPadding: EdgeInsets.zero,
                hintText: "粘贴地址信息，可自动识别并填写，如：张三，129929292928，和湖南省长沙",
                border: InputBorder.none,
              ),
            ),
          ),
          Align(
            alignment: AlignmentGeometry.bottomRight,
            child: SizedBox(
              width: 44,
              height: 23,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: Color(0xffFE6F09),
                  elevation: 0,
                ),
                child: Text("识别", style: TextStyle(fontSize: 12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 基本信息输入框
  Widget _buildBaseInput({
    required String label,
    required String hitText,
    bool readOnly = false,
    Function()? onTap,
    Widget? suffix,
    String? fieldKey,
    String? text,
    Function(String)? onChanged,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          children: [
            Row(
              children: [
                Text(label),
                Expanded(
                  child: TextField(
                    key: fieldKey != null ? Key(fieldKey) : null,
                    onChanged: onChanged,
                    controller: TextEditingController(text: text ?? ""),
                    onTap: onTap,
                    readOnly: readOnly,
                    style: TextStyle(fontSize: 14),
                    textAlign: TextAlign.end,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      hintText: hitText,
                    ),
                  ),
                ),
                suffix ?? SizedBox(),
              ],
            ),
            Divider(),
          ],
        );
      },
    );
  }

  ///详细地址
  Widget _buildDetailAddressInput({String? text, Function(String)? onChanged}) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("详细地址："),
            SizedBox(height: 12),
            Container(
              height: 132,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: BoxBorder.all(width: 1, color: Color(0xffEBEBEB)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  onChanged: onChanged,
                  controller: TextEditingController(text: text ?? ""),
                  maxLines: 3,
                  style: TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    hintText: "请填写详细地址街道/门牌号等",
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        controller.state.id != null ? "编辑地址" : "新增地址",
        style: TextStyle(color: Colors.black),
      ),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
