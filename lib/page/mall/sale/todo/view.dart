import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/fonts.gen.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:live/service/user_service.dart';
import 'package:live/page/mall/sale/todo/controller.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';

class TodoView extends GetView<TodoController> {
  TodoView({super.key});
  UserService userService = Get.find<UserService>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TodoController>(
      builder: (controller) {
        return ScrollFadeHeaderScaffold(
          title: '任务大厅',
          backgroundColor: Colors.white,
          appBarInitialColor: Colors.transparent,
          appBarCollapsedColor: Colors.white,
          leadingInitialColor: Colors.white,
          leadingCollapsedColor: Colors.black,
          titleInitialColor: Colors.white,
          titleCollapsedColor: Colors.black,
          actions: [
            GestureDetector( 
              onTap: () {
                _showRule();
              },
              child: Container(
                margin: EdgeInsets.only(right: 16),
                color: Colors.transparent,
                child: Row(
                  children: [
                    Icon(Icons.help_outline, size: 20, color: Colors.white),
                    SizedBox(width: 4),
                    Text('积分规则', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
          ],
          body: Column(
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 375 / 266,
                    child: Container(
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(Assets.images.todo.header.path),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 28),
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Spacer(),
                            Text(
                              "积分兑好物",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Obx(
                              () => Text(
                                "${userService.user.value.integral ?? 0}",
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 36,
                                  color: Colors.white,
                                  height: 50 / 36,
                                  letterSpacing: 2,
                                  shadows: [
                                    Shadow(
                                      color: Color.fromRGBO(211, 56, 0, 0.86),
                                      offset: Offset(0, 2),
                                      blurRadius: 4,
                                    ),
                                  ],
                                  fontStyle: FontStyle.normal,
                                  // text-transform: none is default in Flutter Text
                                ),
                              ),
                            ),
                            // Container(height: 1, width: 218, color: Colors.white),
                            SizedBox(height: 12),
                            // DefaultTextStyle(
                            //   style: TextStyle(
                            //     fontSize: 12,
                            //     fontWeight: FontWeight.w300,
                            //     color: Colors.white,
                            //     fontFamily: FontFamily.pingFangSC,
                            //   ),
                            //   child: Row(
                            //     children: [
                            //       Text("累计积分：102020"),
                            //       SizedBox(width: 8),
                            //       Text("累计积分：102020"),
                            //     ],
                            //   ),
                            // ),
                            SizedBox(height: 14),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                width: Get.width,
                constraints: BoxConstraints(minHeight: Get.height - 266),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.white),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    SizedBox(height: 16),
                    Text(
                      '做任务领积分',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 16),
                    _buildTodoItem(
                      Assets.images.todo.qdyl.path,
                      "签到有礼",
                      "每日签到奖励",
                      complete: controller.state.signComplete,
                      () async {
                        controller.toSignIn();
                 
                      },
                    ),
                    Builder(
                      builder: (context) {
                        if (!controller.state.visibleTask) {
                          return SizedBox.shrink();
                        }
                        return Column(
                          children: [
                            SizedBox(height: 16),
                            _buildTodoItem(
                              Assets.images.todo.dtyl.path,
                              "答题有礼",
                              "每日答题奖励",
                              complete: controller.state.questionComplete,
                              () async {
                                if (!controller.state.questionComplete) {
                                  await  Get.toNamed("${Get.currentRoute}/question");
                                   await controller.init();
                                }
                              },
                            ),
                          ],
                        );
                      }
                    ),
                    Builder(
                      builder: (context) {
                        if (!controller.state.visibleTask) {
                          return SizedBox.shrink();
                        }

                        return Column(
                          children: [
                            SizedBox(height: 16),
                            _buildTodoItem(
                              Assets.images.todo.zjyl.path,
                              "转介有礼",
                              "",
                              complete: false,
                              () async {
                            
                                  await Get.toNamed("${Get.currentRoute}/share");
                                  await controller.init();
                              },
                            ),
                          ],
                        );
                      }
                    ),
                    Builder(
                      builder: (context) {
                        if (!controller.state.visibleVideo) {
                          return SizedBox.shrink();
                        }

                        return Column(
                          children: [
                            SizedBox(height: 16),
                            _buildTodoItem(
                              Assets.images.todo.ksp.path,
                              "看视频有礼",
                              "每日看视频奖励",
                              complete: controller.state.videoComplete,
                              () async {
                                if (!controller.state.videoComplete) {
                                  await Get.toNamed("${Get.currentRoute}/video");
                                  await controller.init();
                                }
                              },
                            ),
                          ],
                        );
                      }
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildTodoItem(
    String image,
    String title,
    String desc,
    VoidCallback onPressed,
    {
      bool complete = false,
    }
  ) {
    return Row(
      children: [
        Image.asset(image, width: 48, height: 48),
        Column(
          crossAxisAlignment: .start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            Text(
              desc,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
        Spacer(),
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(74, 34),
            maximumSize: Size(74, 34),
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            backgroundColor: Colors.transparent, // To support gradient
            elevation: 0,
          ),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFEE8441), Color(0xFFE8563D)],
              ),
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
            child: Container(
              alignment: Alignment.center,
              width: 74,
              height: 34, 
              child: Text(complete ? "已完成" : "去完成", style: TextStyle(color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }

  _showRule() {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "积分规则",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Html(data: controller.state.pointsRule),
            SizedBox(height: 16),
            Center(
              child: SafeArea(
                child: SizedBox(
                  width: 316,
                  height: 40,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFC66518),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () {
                      Get.back();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '返回',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _showRandomCodeDialog(BuildContext context) async {
    Get.dialog(
      AlertDialog(
        content: Container(
          height: 200,
          width: Get.width,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "身份验证 ",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text("请输入正确的验证码后，继续观看"),
              SizedBox(height: 16),
              Container(
                height: 42,
                padding: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: '请输入验证码',
                        ),
                      ),
                    ),
                    SizedBox(width: 5),
                    Container(height: 30, width: 1, color: Colors.grey),
                    SizedBox(width: 5),
                    Text(
                      "6666",
                      style: TextStyle(
                        color: Color(0xffFF623C),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Spacer(),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(16),
                  ),
                  minimumSize: Size(190, 38),
                  elevation: 0,
                  backgroundColor: Color(0xffC66518),
                ),
                child: Text("确定"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
