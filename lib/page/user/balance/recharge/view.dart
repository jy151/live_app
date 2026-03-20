import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter/src/widgets/framework.dart';

class RechargeView extends GetView<RechargeController> {
  RechargeView({super.key});
  UserService userService = Get.find<UserService>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RechargeController>(
      builder: (controller) {
        return Scaffold(
          resizeToAvoidBottomInset: false, // 默认就是 true
          backgroundColor: Colors.white,
          appBar: _buildAppBar(),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(height: 16, width: 3, color: Color(0xffE0A21D)),
                    SizedBox(width: 5),
                    Text(
                      "我的余额：",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Text("￥ ${controller.state.user_now_money}"),
                  ],
                ),
                SizedBox(height: 16),
                //充值套餐
                _buildRechargePackage(),
                SizedBox(height: 16),
                //自定义输入
                // _buildBaseInput(),
                //充值说明
                SizedBox(height: 16),
                Text("充值说明", style: TextStyle(fontWeight: FontWeight.w500)),
                SizedBox(height: 10),
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: controller.state.recharge_attention.length,
                  itemBuilder: (context, index) {
                    var item = controller.state.recharge_attention[index];
                    return Text(item, style: TextStyle(fontSize: 12, color: Colors.grey));
                  },
                ),
                // Text(
                //   "充值后账户的金额不能提现，可用户商城消费使用。账户充值出现问题可联系商城客服，也可以拨打商城客服热线:400-8888-888",
                //   style: TextStyle(fontSize: 12, color: Colors.grey),
                // ), 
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
                    onPressed: () async {
                     await  Get.toNamed("${Get.currentRoute}/method", arguments: {
                        "method": "recharge",
                        "rechar_id": controller.state.list[controller.state.selectedIndex]['id'],
                        "price": controller.state.list[controller.state.selectedIndex]['price'],
                      });
                      await controller.getList();
                    },
                    child: Text(
                      "立即充值",
                      style: TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 32),
              ],
            ),
          ),
        );
      }
    );
  }

  Widget _buildBaseInput() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      height: 52,
      color: Color(0xffF8F8F8),
      child: Row(
        children: [
          Text(
            "￥",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          SizedBox(width: 8),
          Expanded(
            child: TextField(
              style: TextStyle(fontSize: 16),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: "自定义数量（1-5000）",
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 充值套餐
  Widget _buildRechargePackage() {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: controller.state.list.length ?? 0,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 108 / 48,
      ),
      itemBuilder: (context, index) => Builder(
        builder: (context) {
          var item = controller.state.list[index];
          var bgColor = controller.state.selectedIndex == index ? Color(0xffff8c00) : Color(0xfff7f7f7);
          var labelColor = controller.state.selectedIndex == index ? Colors.white : Color(0xffD8D8D8);
          return GestureDetector(
            onTap: () {
              controller.state.selectedIndex = index;
              controller.update();
            },
            child: Container(
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadiusGeometry.circular(6),
              ),
            
              child: Center(
                child: Text.rich(
                  style: TextStyle(),
                  TextSpan(
                    children: [
                      TextSpan(
                        text: "￥",
                        style: TextStyle(color: labelColor),
                      ),
                      TextSpan(
                        text: item['price'].toString(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: labelColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("我的余额", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
