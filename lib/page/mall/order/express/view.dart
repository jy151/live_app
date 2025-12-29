import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/gen/assets.gen.dart';

class OrderExpressView extends GetView<OrderExpressController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderExpressController>(
      builder: (controller) {
        return Scaffold(
          appBar: _buildAppBar(),
          body: Column(
            children: [
              _buildHeader(
                expressNo: controller.state.orderInfo['delivery_id'] ?? '',
                expressName: controller.state.orderInfo['delivery_name'] ?? '',
                sender: controller.state.orderInfo['user_name'] ?? '',
                senderPhone: controller.state.orderInfo['user_phone'] ?? '',
                fromCity: controller.state.orderInfo['user_city'] ?? '',
                toCity: controller.state.orderInfo['send_city'] ?? '',
              ),
              buildTimeLine(controller.state.timeLine),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader({
    String expressName = '中通快递',
    String expressNo = '3283829920202838',
    String sender = '小米',
    String senderPhone = '12839202938',
    String fromCity = '长沙市',
    String toCity = '长沙市',
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // 快递信息条和复制按钮
            Container(
              color: Color(0xFFCB7925),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '$expressName：$expressNo',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      await copyText(expressNo);
                      // 可选：添加已复制提示
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Color(0xFFF7E5CE),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.copy, size: 15, color: Color(0xFFCB7925)),
                          SizedBox(width: 2),
                          Text(
                            '复制单号',
                            style: TextStyle(
                              color: Color(0xFFCB7925),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 下方主体白底
            Container(
              color: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  // 发件人信息列
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sender,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        senderPhone,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF999999),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 26),
                  // 城市与箭头部分
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          fromCity,
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Center(
                            child: Image.asset(
                              Assets.images.order.from.path, // 注意图片路径
                              height: 8,
                              width: 40,
                              fit: BoxFit.fitWidth,
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          toCity,
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("物流信息", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Color(0xfff7f7f7),
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }

  Widget buildTimeLine(List timeLine) {
    // 如果没有数据，显示空状态
    if (timeLine.isEmpty) {
      return Center(
        child: Text('暂无物流信息', style: TextStyle(color: Color(0xff999999))),
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: 20, left: 24, right: 24, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(timeLine.length, (index) {
          final item = timeLine[index];
          final isFirst = index == 0;
          final isLast = index == timeLine.length - 1;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 时间线部分
                Column(
                  children: [
                    // 顶部连线（第一个节点不需要）
                    if (!isFirst)
                      Container(width: 2, height: 16, color: Color(0xffe5e5e5)),
                    // 时间点
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: isFirst ? Color(0xffFC673A) : Color(0xffe5e5e5),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                    // 底部连线（延伸到下一个节点，最后一个节点不需要）
                    if (!isLast)
                      Expanded(
                        child: Container(width: 2, color: Color(0xffe5e5e5)),
                      ),
                  ],
                ),
                SizedBox(width: 10),
                // 内容部分
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['time'] ?? "",
                          style: TextStyle(
                            color: Color(0xff999999),
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: item['status'] != null
                                    ? "【${item['status']}】"
                                    : "",
                                style: TextStyle(
                                  color: Color(0xff666666),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(text: "  "),
                              // TextSpan(
                              //   text: item['desc'] ?? "",
                              //   style: TextStyle(
                              //     color: isFirst ? Color(0xffFC673A) : Color(0xff333333),
                              //     fontSize: 14,
                              //     fontWeight: isFirst ? FontWeight.bold : FontWeight.normal,
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
