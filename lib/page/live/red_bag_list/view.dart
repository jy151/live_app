import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/page/live/red_bag_list/controller.dart';

class RedBagListView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<RedBagListController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: Color(0xfff7f7f7),
          appBar: _buildAppBar(),
          body: SmartRefresher(
            controller: controller.refreshController,
            onRefresh: controller.onRefresh,
            onLoading: controller.onLoading,
            enablePullDown: true,
            enablePullUp: true,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Assets.images.user.redBag.image(
                              width: 16,
                              height: 16,
                            ),
                            SizedBox(width: 8),
                            Text('我的红包'),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              "${controller.state.count}个",
                              style: TextStyle(
                                fontSize: 33,
                                fontWeight: FontWeight.bold,
                                color: Color(0xffC66518),
                              ),
                            ),
                            Spacer(),
                            Text(
                              "${controller.state.sum_money}元",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xffC66518),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),

                    itemCount: controller.state.time.length,
                    itemBuilder: (context, index) {
                      var time = controller.state.time[index];
                      var list = controller.state.list
                          .where((element) => element['time_key'] == time)
                          .toList();
                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        color: Colors.white,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.state.time[index],
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xff999999),
                              ),
                            ),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: list.length,
                              itemBuilder: (context, index) =>
                                  _buildLuckyBagItem(context, list[index]),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text('红包统计', style: TextStyle(color: Colors.black)),
      centerTitle: true,
      backgroundColor: Color(0xfff7f7f7),
      elevation: 0,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.black),
    );
  }

  Widget _buildLuckyBagItem(context, item) {
    return ListTile(
      title: Text(item['title']),
      subtitle: Text(item['add_time'].toString()),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Assets.images.user.redBag.image(width: 16, height: 16),
          SizedBox(width: 8),
          Text(
            "+${item['balance']}元",
            style: TextStyle(fontSize: 12, color: Color(0xffF15D39)),
          ),
        ],
      ),
    );
  }
}
