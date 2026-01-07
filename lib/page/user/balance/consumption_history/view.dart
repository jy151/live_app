import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/wigets/category_list.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class ConsumptionHistoryView extends GetView<ConsumptionHistoryController> {
  const ConsumptionHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ConsumptionHistoryController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: _buildAppBar(),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        controller.changeType(0);
                      },
                      child: CategoryItem(
                        label: "全部",
                        select: controller.state.type == 0,
                      ),
                    ),
                    SizedBox(width: 50),
                    GestureDetector(
                      onTap: () {
                        controller.changeType(1);
                      },
                      child: CategoryItem(
                        label: "消费",
                        select: controller.state.type == 1,
                      ),
                    ),
                    SizedBox(width: 50),
                    GestureDetector(
                      onTap: () {
                        controller.changeType(2);
                      },
                      child: CategoryItem(
                        label: "收益",
                        select: controller.state.type == 2,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SmartRefresher(
                  controller: controller.refreshController,
                  onRefresh: controller.onRefresh,
                  onLoading: controller.onLoading,
                  enablePullDown: true,
                  enablePullUp: true,
                  child: ListView.builder(
                    itemCount: controller.state.times.length,
                    itemBuilder: (BuildContext context, int index) {
                      var item = controller.state.times.toList()[index];
                      var orderList = controller.state.list
                          .where((element) => element['time_key'] == item)
                          .toList();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: item,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      // TextSpan(
                                      //   text: "",
                                      //   style: TextStyle(fontSize: 11),
                                      // ),
                                    ],
                                  ),
                                ),
                                // Icon(Icons.arrow_drop_down, size: 18),
                              ],
                            ),
                          ),
                          ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: orderList.length,
                            itemBuilder: (BuildContext context, int index) =>
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.only(
                                        left: 12,
                                        right: 12,
                                        top: 20,
                                        bottom: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                orderList[index]['title'],
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                orderList[index]['add_time'],
                                                style: TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Spacer(),
                                          Builder(
                                            builder: (context) {
                                              var number =
                                                  orderList[index]['number'];
                                              if (orderList[index]['status'] ==
                                                  1) {
                                                number = "-" + number;
                                              }
                                              return Text(
                                                number,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    Divider(
                                      height: 2,
                                      color: Color(0xfff1f1f1),
                                    ),
                                  ],
                                ),
                          ),
                          Container(height: 6, color: Color(0xfff1f1f1)),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text("账单明细", style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }
}
