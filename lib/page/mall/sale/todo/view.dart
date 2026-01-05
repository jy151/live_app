import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/fonts.gen.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/mall/sale/todo/controller.dart';
import 'package:live/wigets/scroll_fade_header_scaffold.dart';

class TodoView extends GetView<TodoController> {
  const TodoView({super.key});

  @override
  Widget build(BuildContext context) {
    return ScrollFadeHeaderScaffold(
      title: '任务大厅',
      backgroundColor: Colors.white,
      appBarInitialColor: Colors.transparent,
      appBarCollapsedColor: Colors.white,
      leadingInitialColor: Colors.white,
      leadingCollapsedColor: Colors.black,
      titleInitialColor: Colors.white,
      titleCollapsedColor: Colors.black,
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
                        Text(
                          "2000",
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
                        Container(height: 1, width: 218, color: Colors.white),
                        SizedBox(height: 12),
                        DefaultTextStyle(
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                            fontFamily: FontFamily.pingFangSC,
                          ),
                          child: Row(
                            children: [
                              Text("累计积分：102020"),
                              SizedBox(width: 8),
                              Text("累计积分：102020"),
                            ],
                          ),
                        ),
                        SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 18,

                right: 16,
                child: SafeArea(
                  bottom: false,
                  child: GestureDetector(
                    onTap: () {},
                    child: Row(
                      children: [
                        Icon(Icons.help_outline, size: 20, color: Colors.white),
                        SizedBox(width: 4),
                        Text('积分规则', style: TextStyle(color: Colors.white)),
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
                  "每日签到奖励3积分",
                  () {},
                ),
                SizedBox(height: 16),
                _buildTodoItem(
                  Assets.images.todo.dtyl.path,
                  "答题有礼",
                  "每日签到奖励3积分",
                  () {},
                ),
                SizedBox(height: 16),
                _buildTodoItem(
                  Assets.images.todo.zjyl.path,
                  "转介有礼",
                  "每日签到奖励3积分",
                  () {},
                ),
                SizedBox(height: 16),
                _buildTodoItem(
                  Assets.images.todo.ksp.path,
                  "看视频有礼",
                  "每日签到奖励3积分",
                  () {},
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoItem(
    String image,
    String title,
    String desc,
    VoidCallback onPressed,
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
              child: Text("去完成", style: TextStyle(color: Colors.white)),
            ),
          ),
        ),
      ],
    );
  }
}
