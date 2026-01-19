import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';
import 'package:live/page/mall/sale/todo/signIn/controller.dart';

class SignInView extends GetView<SignInController> {
  final UserService userService = Get.find<UserService>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SignInController>(
      builder: (controller) {
        return ScrollFadeHeaderScaffold(
          title: '任务大厅',
          backgroundColor: Color(0xfff7f7f7),
          appBarInitialColor: Colors.transparent,
          appBarCollapsedColor: Colors.white,
          leadingInitialColor: Colors.white,
          leadingCollapsedColor: Colors.black,
          titleInitialColor: Colors.white,
          titleCollapsedColor: Colors.black,
          body: SmartRefresher(
            controller: controller.refreshController,
            onRefresh: controller.onRefresh,
            onLoading: controller.onLoading,
            enablePullDown: true,
            enablePullUp: true,

            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: Get.width,
                    child: Column(
                      children: [
                        Assets.images.todo.signHeader.image(
                          fit: BoxFit.fitWidth,
                          width: Get.width,
                        ),
                        Transform.translate(
                          offset: Offset(0, -120),
                          child: Column(
                            children: [
                              DefaultTextStyle(
                                style: TextStyle(color: Colors.white),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: Obx(
                                    () => Row(
                                      children: [
                                        Text(
                                          "${userService.user.value.integral}",
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: .w600,
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Text("积分"),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 10),
                              Container(
                                padding: EdgeInsets.all(16),
                                margin: EdgeInsets.symmetric(horizontal: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: .start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          "已连续签到 ${controller.state.continuousSignDays} 天",
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: .w600,
                                          ),
                                        ),
                                        Spacer(),
                                        GestureDetector(
                                          onTap: () {
                                            Get.toNamed(
                                              "${AppRouters.mall_sale_points}/detail",
                                            );
                                          },
                                          child: Text(
                                            "查看积分明细",
                                            style: TextStyle(
                                              color: Color(0xffC66518),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10),
                                    GridView.builder(
                                      padding: EdgeInsets.zero,
                                      itemCount:
                                          controller.state.signList.length,
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 7,
                                            childAspectRatio: 42 / 56,
                                            mainAxisSpacing: 10,
                                            crossAxisSpacing: 10,
                                          ),
                                      itemBuilder: (context, index) {
                                        return _buildItem(index);
                                      },
                                    ),
                                    SizedBox(height: 10),

                                    GestureDetector(
                                      onTap: () {
                                        controller.signIn();
                                      },
                                      child: Center(
                                        child: Container(
                                          width: 231,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Color(0xFFEE8441),
                                                Color(0xFFE8563D),
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              28,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Builder(
                                            builder: (context) {
                                              return Text(
                                                controller.state.checkSign
                                                    ? '已签到'
                                                    : '签到',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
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

                  /// 积分列表
                  Transform.translate(
                    offset: Offset(0, -110),
                    child: Container(
                      width: Get.width,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(color: Colors.white),
                      child: Column(
                        crossAxisAlignment: .start,

                        children: [
                          Text(
                            "签到记录",
                            style: TextStyle(fontSize: 16, fontWeight: .w600),
                          ),
                          SizedBox(height: 10),
                          ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: controller.state.list.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: Row(
                                  children: [
                                    Assets.images.todo.calendar.image(
                                      width: 48,
                                      height: 48,
                                    ),
                                    SizedBox(width: 4),
                                    Column(
                                      crossAxisAlignment: .start,
                                      children: [
                                        Text(
                                          controller.state.list[index]['title'],
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: .w600,
                                          ),
                                        ),
                                        Text(
                                          controller
                                              .state
                                              .list[index]['add_time'],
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
                                          "${controller.state.list[index]['balance'] ?? 0} 积分",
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
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  _buildItem(int index) {
    var item = controller.state.signList[index];

    var is_sign = item['is_sign'];
    if (is_sign) {
      return Container(
        decoration: BoxDecoration(
          color: Color(0xFFB6B6B6),
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
        child: DefaultTextStyle(
          style: TextStyle(color: Colors.white, fontSize: 12),
          child: Column(
            children: [
              Spacer(),
              Text("${item['day']}"),
              Spacer(),
              Assets.images.todo.yes.image(width: 34, height: 22),
              Spacer(),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Color(0xFFF6F6F6),
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
      child: DefaultTextStyle(
        style: TextStyle(color: Color(0xff666666), fontSize: 12),
        child: Column(
          children: [
            Spacer(),
            Text("${item['point']}"),
            Spacer(),
            Assets.images.todo.point.image(width: 16, height: 16),
            Spacer(),
            Builder(
              builder: (context) {
                var day = item['day'].split('/').last;
                if (day == '0${DateTime.now().day}') {
                  return Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    color: Color(0xFFC66518),
                    child: Center(
                      child: Text(
                        "今天",
                        style: TextStyle(color: Colors.white, fontSize: 7),
                      ),
                    ),
                  );
                }
                return Text(item['day']);
              },
            ),
          ],
        ),
      ),
    );
  }

  // PreferredSizeWidget _buildAppBar() {
  //   return AppBar(
  //     title: Text("申请退货", style: TextStyle(color: Colors.black)),
  //     centerTitle: true,
  //     backgroundColor: Colors.white,
  //     elevation: 0,
  //     shadowColor: Colors.transparent,
  //     iconTheme: IconThemeData(color: Colors.black),
  //   );
  // }
}
