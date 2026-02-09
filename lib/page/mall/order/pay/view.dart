import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter/src/widgets/framework.dart';

class PayView extends GetView<PayController> {
  const PayView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // 默认就是 true
      appBar: _buildAppBar(),
      backgroundColor: Color(0xfff6f6f6),
      body: GetBuilder<PayController>(
        builder: (controller) {
          return SizedBox(
            width: Get.width,
            child: Column(
              children: [
                SizedBox(height: 63),
                Text(
                  "￥ ${controller.state.pay_price}",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("剩余支付时间：", style: TextStyle(fontSize: 16)),
                    buildTimeOut(),
                  ],
                ),
                SizedBox(height: 30),
                Padding(
                  padding: EdgeInsetsGeometry.symmetric(horizontal: 16),
                  child: Container(
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadiusGeometry.circular(10),
                    ),
                    child: Column(
                      children: [
                        // _buildMethodItem(
                        //   iconPath: Assets.images.balance.wechat.path,
                        //   title: "微信支付",
                        //   remark: "使用微信快捷支付",
                        //   select: controller.state.payFun == 'wexin',
                        //   tap: () => controller.setPayFun('wexin'),
                        // ),
                        // Divider(),
                        Builder(
                          builder: (context) {
                            var userService = Get.find<UserService>();
                            return _buildMethodItem(
                              iconPath: Assets.images.balance.wallet.path,
                              title: "余额支付",
                              remark: "可用余额¥${userService.user.value.nowMoney}",
                              select: controller.state.payFun == 'yue',
                              tap: () => controller.setPayFun('yue'),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                Spacer(),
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
                    onPressed: () {
                      // Get.toNamed("${Get.currentRoute}/status");
                      controller.pay();
                    },
                    child: Text(
                      "确认付款",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMethodItem({
    required String iconPath,
    required String title,
    required String remark,
    required Function tap,
    bool select = false,
  }) {
    return GestureDetector(
      onTap: () => tap(),
      child: Container(
        color: Colors.transparent,
        child: Row(
          children: [
            Image.asset(iconPath, height: 48, width: 48),
            SizedBox(width: 16),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  remark,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            Spacer(),
            AppCheckbox(value: select, onChanged: (value) => {tap()}),
            SizedBox(width: 16),
          ],
        ),
      ),
    );
  }

  Widget buildTimeOut() {
    return GetBuilder<PayController>(
      builder: (controller) {
        final time = controller.state.time;
        return DefaultTextStyle(
          style: TextStyle(color: Colors.white, fontSize: 12),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadiusGeometry.circular(2),
                ),
                child: Text(time[0]),
              ),
              Text(" : ", style: TextStyle(color: Colors.black)),
              Container(
                padding: EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadiusGeometry.circular(2),
                ),
                child: Text(time[1]),
              ),
              Text(" : ", style: TextStyle(color: Colors.black)),
              Container(
                padding: EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadiusGeometry.circular(2),
                ),
                child: Text(time[2]),
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("支付", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
