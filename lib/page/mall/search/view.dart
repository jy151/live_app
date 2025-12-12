import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide SearchController;
import 'package:from_css_color/from_css_color.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/mall/search/controller.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/wigets/search_input.dart';
import 'package:waterfall_flow/waterfall_flow.dart';

class SearchView extends GetView<SearchController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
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

                            borderColor: Colors.transparent,
                            backgroundColor: Colors.white,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            //关闭当前页面跳转到指定页面
                            Get.offNamedUntil(AppRouters.search_result, (route) => route.settings.name != AppRouters.search_result);
                          },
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
                      Text(
                        "历史记录",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 12,

                        children: List.generate(3, (i) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0xfff4f4f4),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text("香蕉"),
                          );
                        }),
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
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 0,
                          crossAxisSpacing: 0,
                          childAspectRatio: 5.1,
                        ),
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: 6,
                        itemBuilder: (context, index) {
                          return Container(
                            alignment: Alignment.centerLeft,

                            child: Row(
                              children: [
                                Text("苹果"),
                                SizedBox(width: 4,),
                                Image.asset(Assets.images.common.hot2.path,height: 12,width: 12,)

                              ],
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
  }
}
