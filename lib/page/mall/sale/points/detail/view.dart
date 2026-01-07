import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/mall/sale/points/detail/controller.dart';

class PointsDetailView extends GetView<PointsDetailController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<PointsDetailController>(
      builder: (controller) {
        return Scaffold(appBar: _buildAppBar(), body: _buildBody());
      },
    );
  }

  Widget _buildBody() {
    return SmartRefresher(
      controller: controller.refreshController,
      onRefresh: controller.onRefresh,
      onLoading: controller.onLoading,
      enablePullDown: true,
      enablePullUp: true,
      child: SingleChildScrollView(
        child: Column(
          children: [
            ListView.builder(
              itemCount: controller.state.times.length,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                var time = controller.state.times.toList()[index];
                var orderList = controller.state.list
                    .where((element) => element['time_key'] == time)
                    .toList();
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  margin: EdgeInsets.only(bottom: 10),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        time,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      ListView.builder(
                        itemCount: orderList.length,
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: (BuildContext context, int index) {
                          var order = orderList[index];
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Column(
                                  crossAxisAlignment: .start,
                                  children: [
                                    Text(
                                      order['title'],
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: .w600,
                                      ),
                                    ),
                                    Text(
                                      order['add_time'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xff666666),
                                      ),
                                    ),
                                  ],
                                ),
                                Spacer(),
                                Row(
                                  children: [
                                    Assets.images.todo.point.image(
                                      width: 30,
                                      height: 30,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      "${order['balance'] ?? 0} 积分",
                                      style: TextStyle(
                                        color: Color(0xffF15D39),
                                        fontWeight: .w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      shadowColor: Colors.transparent,
      title: Text('积分明细', style: TextStyle(color: Colors.black)),
      iconTheme: IconThemeData(color: Colors.black),
      centerTitle: true,
    );
  }
}
