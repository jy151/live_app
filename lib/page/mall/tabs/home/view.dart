import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/router/app_routers.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:live/wigets/search_input.dart';
import 'package:live/wigets/category_list.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:cached_network_image/cached_network_image.dart';

///商城首页
class HomeView extends GetView<HomeController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fromCssColor("#F8F8F8"),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 335,
                  width: Get.width,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      height: 255,
                      width: Get.width,
                      child: Swiper(
                        onIndexChanged: controller.onSwiperIndexChanged,
                        autoplay: true,
                        itemCount: 10,
                        itemBuilder: _buildSwiperItem,
                      ),
                    ),
                  ),
                ),
                //顶部搜索
                Positioned(
                  top: 0,
                  child: Container(
                    width: Get.width,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: SafeArea(
                      child: Column(
                        children: [
                          Padding(
                            padding: EdgeInsetsGeometry.only(top: 8),
                            child: Row(
                              children: [
                                Container(
                                  height: 21,
                                  width: 30,
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: AssetImage(
                                        Assets.images.home.logo.path,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "望驼商城",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "快递直发,省钱更省心",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8),
                          SearchInput(
                            hintText: '这些地方你来过吗',
                            backgroundColor: Colors.transparent,
                            borderColor: Colors.black26,
                            readOnly: true,
                            tap: () {
                              Get.toNamed(AppRouters.search);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                //轮播图指示点
                Positioned(
                  bottom: 120,
                  child: SizedBox(
                    width: Get.width,
                    height: 8,
                    child: Center(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        itemCount: 10,
                        physics: NeverScrollableScrollPhysics(),
                        itemBuilder: _buildIndicator,
                      ),
                    ),
                  ),
                ),
                //轮播菜单
                Positioned(
                  bottom: 0,
                  child: Container(
                    width: Get.width,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _buildSwiperMenuItem(
                            label: "爆款商品",
                            imagePath: Assets.images.home.menu1.path,
                            onTap: () {
                              Get.toNamed(AppRouters.mall_goods_explosive_goods);
                            },
                          ),
                          _buildSwiperMenuItem(
                            label: "热门商品",
                            imagePath: Assets.images.home.menu2.path,
                            onTap: () {
                              Get.toNamed(AppRouters.mall_goods_hot_goods);
                            },
                          ),
                          _buildSwiperMenuItem(
                            label: "新品商品",
                            imagePath: Assets.images.home.menu3.path,
                            onTap: () {
                              Get.toNamed(AppRouters.mall_goods_new_products);
                            },
                          ),
                          _buildSwiperMenuItem(
                            label: "任务大厅",
                            imagePath: Assets.images.home.menu4.path,
                            onTap: () {
                              Get.toNamed(AppRouters.mall_sale_todo);
                            },
                          ),
                          _buildSwiperMenuItem(
                            label: "积分商城",
                            imagePath: Assets.images.home.menu5.path,
                            onTap: () {
                              Get.toNamed(AppRouters.mall_sale_points);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  //----------------领卷购物
                  AspectRatio(
                    aspectRatio: 335 / 88,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: AssetImage(
                            Assets.images.home.flashSaleBg.path,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Row(
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "先领券 再购物",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  "领取下单·享购物优惠",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(width: 4),
                            Expanded(
                              child: Row(
                                children: [
                                  //优惠券
                                  _buildCouponItem(
                                    price: "￥20",
                                    remark: "满127可用",
                                    type: "无门槛",
                                  ),
                                  SizedBox(width: 8),
                                  _buildCouponItem(
                                    price: "￥20",
                                    remark: "满127可用",
                                    type: "无门槛",
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  //限时秒杀
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.only(left: 10),
                              width: 207,
                              height: 32,
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: AssetImage(
                                    Assets.images.home.seckillTime.path,
                                  ),
                                ),
                              ),
                              child: Text.rich(
                                TextSpan(
                                  text: "限时秒杀",
                                  style: TextStyle(fontSize: 16),
                                  children: [
                                    TextSpan(
                                      text: "距离结束：00:54:34",
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            Spacer(),
                            Text("更多", style: TextStyle(color: Colors.grey)),
                            Icon(
                              Icons.keyboard_arrow_right_sharp,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            _buildFlashSaleGoodsItem(),
                            _buildFlashSaleGoodsItem(),
                            _buildFlashSaleGoodsItem(),
                            _buildFlashSaleGoodsItem(),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16),
                  //直播专场
                  Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFFFEEDD3), // 0%
                          Color(0xFFFFFFFF), // 31%
                        ],
                        stops: [0.0, 0.31], // 对应 0% 和 31%
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              "直播专场",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: fromCssColor("#F35240"),
                              ),
                            ),
                            Spacer(),
                            Text("查看", style: TextStyle(color: Colors.grey)),
                            Icon(
                              Icons.keyboard_arrow_right_sharp,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Stack(
                          children: [
                            SizedBox(
                              height: 74,
                              width: double.infinity,
                              child: Swiper(
                                itemCount: 10,
                                autoplay: true,
                                //指示器
                                onIndexChanged: (value) =>
                                    controller.onChangeLiveSwiperIndex,
                                itemBuilder: (context, index) => Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    image: DecorationImage(
                                      fit: BoxFit.fill,
                                      image: CachedNetworkImageProvider(
                                        "https://picsum.photos/300/200?random=2",
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6),
                        GridView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 6,
                                crossAxisSpacing: 6,
                                childAspectRatio: 111 / 156,
                              ),
                          itemCount: 3,
                          itemBuilder: (index, context) => SizedBox(
                            child: Column(
                              children: [
                                Stack(
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 111 / 130,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          image: DecorationImage(
                                            fit: BoxFit.fill,
                                            image: CachedNetworkImageProvider(
                                              "https://picsum.photos/300/200?random=2",
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      left: 6,
                                      child: Container(
                                        padding: EdgeInsets.only(right: 2),
                                        alignment: Alignment.centerRight,
                                        width: 60,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          image: DecorationImage(
                                            image: AssetImage(
                                              Assets.images.home.liveing.path,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          "直播中",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Text("精油直播间"),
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
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18),

                  ///===============商品列表
                  //商品分类
                  SizedBox(
                    height: 22,
                    child: Row(
                      children: [
                        Expanded(child: CategoryList()),
                        Image.asset(
                          Assets.images.home.more.path,
                          width: 20,
                          height: 20,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 11),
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
                              borderRadius: BorderRadius.all(
                                Radius.circular(9),
                              ),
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
                                      TextSpan(
                                        text: "¥ 17.55",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                  style: TextStyle(
                                    color: fromCssColor("#F15D39"),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: 8,
                            right: 9,
                            child: Image.asset(
                              Assets.images.common.car.path,
                              width: 28,
                              height: 28,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ///构建轮播组件
  Widget _buildSwiperItem(BuildContext context, int index) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: CachedNetworkImageProvider(
            "https://picsum.photos/300/200?random=2",
          ),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
    );
  }

  ///构建轮播指示点
  Widget _buildIndicator(BuildContext context, int index) {
    return GetBuilder<HomeController>(
      builder: (context) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 2),
          height: 8,
          width: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white.withOpacity(
              index == controller.state.swiperIndex ? 1 : 0.5,
            ),
          ),
        );
      },
    );
  }

  ///构建菜单选项
  Widget _buildSwiperMenuItem({
    required String label,
    required String imagePath,
    Function()? onTap,
  }) {
    return GestureDetector(
      onTap: ()=>onTap?.call(),
      child: Container(
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                image: DecorationImage(image: AssetImage(imagePath)),
              ),
            ),
            SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  ///构建秒杀商品
  Widget _buildFlashSaleGoodsItem() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 83 / 111,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 65 / 72,
                      child: Container(color: Colors.blue),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(243, 105, 105, 1),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                      child: Row(
                        children: [
                          Text("￥10.9", style: TextStyle(color: Colors.white)),
                          Spacer(),
                          CircleAvatar(
                            radius: 10,
                            backgroundColor: Color.fromRGBO(255, 190, 84, 1),
                            child: Text("抢", style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: "专享价",
                    style: TextStyle(color: Colors.red, fontSize: 12),
                    children: [
                      TextSpan(
                        text: "19.9",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  ///构建优惠券选项
  Widget _buildCouponItem({
    required String price,
    required String remark,
    required String type,
  }) {
    return Expanded(
      child: AspectRatio(
        aspectRatio: 109 / 60,
        child: Container(
          decoration: BoxDecoration(
            color: fromCssColor("#fff8d1"),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              price,
                              style: TextStyle(
                                fontSize: 18,
                                color: fromCssColor("#F25B29"),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              remark,
                              style: TextStyle(
                                fontSize: 11,
                                color: fromCssColor("#F25B29"),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              fromCssColor("#F55E29"),
                              fromCssColor('#E34055'),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          "领取",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                height: 16,
                decoration: BoxDecoration(
                  color: fromCssColor("#F9EB7E"),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    "无门槛",
                    style: TextStyle(
                      fontSize: 10,
                      color: fromCssColor("#A8891F"),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
