import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:get/get.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/mall/tabs/shopping_cart/controller.dart';
import 'package:live/wigets/checkbox.dart';
import 'package:waterfall_flow/waterfall_flow.dart';

class ShoppingCartView extends GetView<ShoppingCartController> {
  const ShoppingCartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF8F8F8),
      body: Column(
        children: [
          _buildAppBar(),
          SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  /// 购物车列表
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: 10,
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    itemBuilder: (context, index) {
                      return Container(
                        height: 110,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        margin: EdgeInsets.only(bottom: 12),
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: Row(
                          children: [
                            AppCheckbox(value: true),
                            SizedBox(width: 10),
                            Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: CachedNetworkImage(
                                imageUrl: "https://picsum.photos/200/300.jpg",
                                fit: BoxFit.cover,
                                width: 80,
                                height: 80,
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(height: 4),
                                  Text("头戴式耳机/头戴式耳机",style: TextStyle(fontWeight: FontWeight.bold),),
                                  SizedBox(height: 4),
                                  Text("规格：黑色",style: TextStyle(color: Colors.grey),),
                                  Spacer(),
                                  Row(
                                    children: [
                                      Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(text: "¥"),
                                            TextSpan(
                                              text: "17",
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 20,
                                              ),
                                            ),
                                            TextSpan(text: ".00"),
                                          ],
                                        ),
                                        style: TextStyle(
                                          color: fromCssColor("#F15D39"),
                                        ),
                                      ),
                                      Spacer(),
                                      Image.asset(Assets.images.common.minus.path, width: 16, height: 16),

                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        child: Text("1",style: TextStyle(fontWeight: FontWeight.w500,fontSize: 16)),
                                      ),

                                      Image.asset(Assets.images.common.add.path, width: 16, height: 16),
                                    ],
                                  ),
                                  SizedBox(height: 4)
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  ///失效商品
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 12),
                            child: Row(
                              children: [
                                Text("失效商品 (1)"),
                                Spacer(),
                                Text("一键清空",style: TextStyle(color: fromCssColor("#F15D39")),),
                              ],
                            ),
                          ),
                          Divider(height: 1,),
                          ListView.builder(
                            padding: EdgeInsets.zero,
                              shrinkWrap:  true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: 10,
                              itemBuilder: (context,index)=>  Container(
                            height: 110,
                            decoration: BoxDecoration(

                              borderRadius: BorderRadius.circular(10),
                            ),

                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: Row(
                              children: [
                                AppCheckbox(value: true),
                                SizedBox(width: 10),
                                Container(
                                  clipBehavior: Clip.hardEdge,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: CachedNetworkImage(
                                    imageUrl: "https://picsum.photos/200/300.jpg",
                                    fit: BoxFit.cover,
                                    width: 80,
                                    height: 80,
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 4),
                                      Text("头戴式耳机/头戴式耳机",style: TextStyle(color: Colors.grey),),
                                      SizedBox(height: 4),
                                      Text("规格：黑色",style: TextStyle(color: Colors.grey),),
                                      Spacer(),
                                      Text("此商品已失效",style: TextStyle(color: Colors.grey),),
                                      SizedBox(height: 4)
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: _buildDivider(),
                  ),
                  //商品列表
                  WaterfallFlow.builder(
                    //cacheExtent: 0.0,
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: 10,
                    gridDelegate:
                    SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 5.0,
                      mainAxisSpacing: 5.0,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      return Stack(
                        children: [
                          Container(
                            padding: EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.all(Radius.circular(9)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  clipBehavior: Clip.hardEdge,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(9),
                                    ),
                                  ),
                                  child: CachedNetworkImage(
                                    imageUrl: index % 2 == 0
                                        ? "https://picsum.photos/100/100?random=1"
                                        : "https://picsum.photos/200/300.jpg",
                                    fit: BoxFit.fitWidth,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Container(
                                  padding: EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(2),
                                    ),
                                    color: fromCssColor("#59CE32"),
                                  ),
                                  child: Text(
                                    "新品",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 2),

                                Text(
                                  "韩国X-5夹心巧克力代餐能量棒原味144g糖果送123123123123123",
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 16),
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: fromCssColor("#FFEEE4"),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(2),
                                        ),
                                      ),
                                      child: Text(
                                        "热卖单品",
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: fromCssColor("#F77924"),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: fromCssColor("#FFEEE4"),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(2),
                                        ),
                                      ),
                                      child: Text(
                                        "热卖单品",
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: fromCssColor("#F77924"),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: "折后价"),
                                      TextSpan(text: "¥ 17.55",style: TextStyle(fontWeight: FontWeight.w600,fontSize: 20)),
                                    ],
                                  ),
                                  style: TextStyle(color: fromCssColor("#F15D39")),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                              bottom: 8,
                              right: 9,
                              child: Image.asset(Assets.images.common.car.path,width: 28,height: 28,)
                          )
                        ],
                      );
                    },
                  ),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return  Row(

      children: [
        Spacer(),
        Container(
          width: 56,
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color.fromRGBO(217, 217, 217, 0),
                Color(0xFFD9D9D9),
              ],
            ),
          ),
        ),
        Image.asset(Assets.images.shoppingCart.like.path,width: 25,height: 18,),
        Text("您可能还喜欢"),
        Container(
          width: 56,
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color(0xFFD9D9D9),
                Color.fromRGBO(217, 217, 217, 0),
              ],
            ),
          ),
        ),
        Spacer(),
      ],);
  }
  Widget _buildAppBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              "购物车",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text("（共2件宝贝）", style: TextStyle(fontSize: 16)),
            Spacer(),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Image.asset(
                    Assets.images.shoppingCart.coupon.path,
                    width: 16,
                    height: 16,
                  ),
                  Text("优惠券"),
                ],
              ),
            ),
            SizedBox(width: 8),
            Text("管理", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
