import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/search_input.dart';
import 'package:live/page/mall/search/controller.dart';

class SearchView extends GetView<AppSearchController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppSearchController>(
      builder: (controller) {
        return Container(
          width: Get.width,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 0.45,
              colors: [
                Color.fromRGBO(249, 222, 175, 1),
                Color.fromRGBO(250, 246, 239, 1),
              ],
              stops: [0.2, 1.0],
              tileMode: TileMode.clamp,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      SafeArea(
                        bottom: false,
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 16,
                              ),
                              onPressed: () => Get.back(),
                            ),
                            Expanded(
                              child: SearchInput(
                                hintText: "搜索商品",
                                initialValue: controller.state.keyword,
                                onChanged: (value) =>
                                    controller.state.keyword = value,
                                borderColor: Colors.transparent,
                                backgroundColor: Colors.white,
                              ),
                            ),
                            TextButton(
                              onPressed: () => controller.search(null),
                              child: Text(
                                "搜索",
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                Expanded(
                  child: Container(
                    width: Get.width,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Builder(
                            builder: (context) {
                              var history = controller.state.history;
                              if (history.isEmpty || history.length == 0) {
                                return SizedBox.shrink();
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        "历史记录",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Spacer(),
                                      TextButton(
                                        onPressed: () =>
                                            controller.clearHistory(),
                                        child: Text(
                                          "清空",
                                          style: TextStyle(color: Colors.black),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 16),
                                  Wrap(
                                    alignment: WrapAlignment.start,
                                    spacing: 10,
                                    runSpacing: 12,

                                    children: List.generate(
                                      controller.state.history.length,
                                      (i) {
                                        return GestureDetector(
                                          onTap: () => controller.search(
                                            controller.state.history[i],
                                          ),
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Color(0xfff4f4f4),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              controller.state.history[i],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          SizedBox(height: 16),
                          Text(
                            "热门搜索",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 16),
                          GridView.builder(
                            padding: EdgeInsets.zero,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 0,
                                  crossAxisSpacing: 0,
                                  childAspectRatio: 5.1,
                                ),
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: controller.state.hotKeyword.length,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                onTap: () => controller.search(
                                  controller.state.hotKeyword[index]['name'],
                                ),
                                child: Container(
                                  alignment: Alignment.centerLeft,

                                  child: Row(
                                    children: [
                                      Text(
                                        controller
                                            .state
                                            .hotKeyword[index]['name'],
                                      ),
                                      SizedBox(width: 4),
                                      Image.asset(
                                        Assets.images.common.hot2.path,
                                        height: 12,
                                        width: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
