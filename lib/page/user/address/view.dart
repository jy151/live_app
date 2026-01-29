import 'controller.dart';
import 'package:get/get.dart';
import 'package:live/wigets/view.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class AddressView extends GetView<AddressController> {
  const AddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff9f9f9),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: GetBuilder<AddressController>(
              builder: (controller) {
                if (controller.state.addressList.isEmpty) {
                  return SmartRefresher(
                    controller: controller.refreshController,
                    onRefresh: controller.onRefresh,
                    onLoading: controller.onLoading,
                    enablePullDown: true,
                    enablePullUp: false,
                    child: ListView(
                      padding: EdgeInsets.only(
                        left: 12,
                        right: 12,
                        bottom: 110,
                      ),
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Image.asset(
                                width: 200,
                                height: 200,
                                Assets.images.address.addressEmpty.path,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return SmartRefresher(
                  controller: controller.refreshController,
                  onRefresh: controller.onRefresh,
                  onLoading: controller.onLoading,
                  enablePullDown: true,
                  enablePullUp: true,
                  child: ListView.builder(
                    itemCount: controller.state.addressList.length,
                    padding: EdgeInsets.only(left: 12, right: 12, bottom: 110),
                    itemBuilder: (BuildContext context, int index) {
                      var item = controller.state.addressList[index];
                      return Container(
                        width: Get.width,
                        padding: EdgeInsets.all(12),
                        margin: EdgeInsets.only(bottom: 6, top: 6),
                        decoration: BoxDecoration(color: Colors.white),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['detail'],
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                            Text(
                              "${item['province']}-${item['city']}-${item['district']}-${item['street']}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              "${item['real_name']} - ${item['phone']}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xff333333),
                              ),
                            ),
                            Divider(),
                            Row(
                              children: [
                                AppCheckbox(
                                  value: item['is_default'] == 1,
                                  onChanged: (value) {
                                    controller.setAddressDefault(item['id']);
                                  },
                                ),
                                SizedBox(width: 5),
                                Text("默认", style: TextStyle(fontSize: 12)),
                                Spacer(),
                                SizedBox(
                                  height: 23,
                                  width: 44,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                    ),
                                    onPressed: () => showConfirmDialog(
                                      context: context,
                                      title: '确认删除',
                                      content: '确认删除该地址吗？',
                                      onConfirm: () {
                                        controller.deleteAddress(item['id']);
                                        Get.back();
                                      },
                                      onCancel: () {},
                                    ),
                                    child: Text(
                                      "删除",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8),
                                SizedBox(
                                  height: 23,
                                  width: 44,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                    ),
                                    onPressed: () {
                                      controller.toDetail(item['id']);
                                    },
                                    child: Text(
                                      "修改",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          SafeArea(
            bottom: true,
            child: Container(
              margin: EdgeInsets.only(bottom: 16),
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
                onPressed: () {
                  controller.toDetail(null);
                },
                child: Text(
                  "新增收货地址",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("地址管理", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
