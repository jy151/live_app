import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';

import 'controller.dart';

class AddressDetailView extends GetView<AddressDetailController> {
  const AddressDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildIdentifyAddressInput(),
              SizedBox(height: 10),
              _buildBaseInput(label: "收货人：", hitText: "请输入收货人姓名"),
              _buildBaseInput(label: "联系手机：", hitText: "请填写联系人手机号"),
              _buildBaseInput(
                label: "地区：",
                hitText: "请选择地区",
                readOnly: true,
                suffix: Icon(Icons.chevron_right, color: Colors.grey),
              ),
              SizedBox(height: 12),
              _buildDetailAddressInput(),
              SizedBox(height: 12,),
              Row(
                children: [
                  Text("设为默认地址："),
                  Spacer(),
                  SizedBox(
                    height: 24,
                    child: CupertinoSwitch(
                      value: true,
                      onChanged: (value) {},
                      activeTrackColor: Color(0xffFE6F09),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 90,),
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
                  onPressed: (){

                  },
                  child: Text(
                    "保存",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              )
            ],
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
    Widget? suffix,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Text(label),
            Expanded(
              child: TextField(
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
  }

  ///详细地址
  Widget _buildDetailAddressInput() {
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
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("新增地址", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
