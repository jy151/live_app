import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/mall/tabs/live_list/controller.dart';
import 'package:live/wigets/category_list.dart';
import 'package:live/wigets/category_tag_list.dart';
import 'package:live/wigets/search_input.dart';

class LiveListView extends GetView<LiveListController> {
  const LiveListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fromCssColor("#F8F7F5"),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: SafeArea(child: SearchInput(hintText: "请输入商品名称")),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CategoryItem(select: true, label: "全部直播"),
                    CategoryItem(select: false, label: "正在直播"),
                    CategoryItem(select: false, label: "即将开播"),
                    CategoryItem(select: false, label: "直播回放"),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(height: 25, child: CategoryTagList()),
                    ),
                    SizedBox(width: 12),
                    Text("筛选", style: TextStyle(fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.symmetric(horizontal: 6),
              itemCount: 10,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 179 / 264,
              ),
              itemBuilder: (context, index) => Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: 179 / 233,
                          child: Container(
                            clipBehavior: Clip.hardEdge,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CachedNetworkImage(
                              imageUrl: "https://picsum.photos/200/300.jpg",
                              fit: BoxFit.fill,
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 6,vertical: 2),
                              width: double.infinity,
                              height: 43,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(8),
                                  bottomRight: Radius.circular(8),
                                ),
                                color: Color.fromRGBO(0, 0, 0, 0.56),
                              ),
                              child: DefaultTextStyle(
                                style: TextStyle(color: Colors.white,fontSize: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("望驼有机全脂奶粉直播中"),
                                    Spacer(),
                                    Text("满200减80"),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                          CircleAvatar(backgroundImage: CachedNetworkImageProvider("https://picsum.photos/200/300.jpg"),radius: 12,),
                            SizedBox(width: 4),
                            Text("xxx的直播间"),
                            Spacer(),
                            Image.asset(
                              Assets.images.common.hot.path,
                              width: 16,
                              height: 16,
                            ),
                            Text(
                              "123",
                              style: TextStyle(fontSize: 12),
                            ),

                        ],),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
