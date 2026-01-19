import 'controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/wigets/goods.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/wigets/errorImage.dart';
import 'package:live/router/app_routers.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:live/wigets/search_input.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/wigets/category_list.dart';
import 'package:live/wigets/category_tag_list.dart';
import 'package:waterfall_flow/waterfall_flow.dart';
import 'package:from_css_color/from_css_color.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:cached_network_image/cached_network_image.dart';

///商城首页
class HomeView extends GetView<HomeController> {
  HomeView({super.key});
  final AuthService authService = Get.find<AuthService>();
  @override
  Widget build(BuildContext context) {
    // 确保 controller 已初始化
    try {
      Get.find<HomeController>();
    } catch (e) {
      Get.put(HomeController(), permanent: false);
    }

    return Scaffold(
      backgroundColor: fromCssColor("#F8F8F8"),
      body: GetBuilder<HomeController>(
        builder: (controller) {
          return Stack(
            children: [
              SmartRefresher(
                controller: controller.refreshController,
                onRefresh: () => controller.onRefresh(),
                child: CustomScrollView(
                  controller: controller.scrollController,
                  slivers: [
                    // SliverToBoxAdapter(child: SizedBox(height: 12)),
                    _buildHeader(),
                    //领劵中心
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            //----------------领卷购物
                            _buildCouponList(),

                            _buildFlashSaleGoods(),

                            _buildLiveData(),
                            SizedBox(height: 16),

                            ///===============商品列表
                            //商品分类
                            SizedBox(
                              height: 22,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GetBuilder<HomeController>(
                                      builder: (context) {
                                        return ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: controller
                                              .state
                                              .goodsCategory
                                              .length,
                                          itemBuilder: (context, index) {
                                            var item = controller
                                                .state
                                                .goodsCategory[index];
                                            return GestureDetector(
                                              onTap: () => controller
                                                  .onChangeGoodsCategory(index),
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                  right: 16,
                                                ),
                                                child: CategoryItem(
                                                  select:
                                                      item['id'] ==
                                                      controller.state.cid,
                                                  label: item['cate_name'],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => showCategoryTopSheet(),
                                    child: Image.asset(
                                      Assets.images.home.more.path,
                                      width: 20,
                                      height: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 11),
                            //商品列表
                            GetBuilder<HomeController>(
                              builder: (controller) {
                                if (controller.state.goodsList.isEmpty) {
                                  return Column(
                                    children: [
                                      Image.asset(
                                        Assets.images.home.empty.path,
                                        height: 200,
                                        width: 200,
                                      ),

                                      Text(
                                        "暂无商品",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      SizedBox(height: 32),
                                    ],
                                  );
                                }
                                return WaterfallFlow.builder(
                                  //cacheExtent: 0.0,
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: controller.state.goodsList.length,
                                  gridDelegate:
                                      SliverWaterfallFlowDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        crossAxisSpacing: 5.0,
                                        mainAxisSpacing: 5.0,
                                      ),
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                        var item =
                                            controller.state.goodsList[index];
                                        return GoodsItem(item: item);
                                      },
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
            ],
          );
        },
      ),
    );
  }

  /// 头部
  Widget _buildHeader() {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 295,
      toolbarHeight: 100,
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final paddingTop = MediaQuery.of(context).padding.top;
          final maxHeight = constraints.biggest.height;
          final minHeight = 100 + paddingTop;
          final t = ((maxHeight - minHeight) / (295 - minHeight)).clamp(
            0.0,
            1.0,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              // 背景轮播图
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: Get.width,
                  child: AspectRatio(
                    aspectRatio: 375 / 255,

                    child: Builder(
                      builder: (context) {
                        if (controller.state.banner.isEmpty) {
                          return SizedBox.shrink();
                        }
                        return Swiper(
                          onIndexChanged: controller.onSwiperIndexChanged,
                          autoplay: true,
                          itemCount: controller.state.banner.length,
                          itemBuilder: _buildSwiperItem,
                        );
                      },
                    ),
                  ),
                ),
              ),
              // 轮播图指示点
              Positioned(
                bottom: 118,
                child: SizedBox(
                  width: Get.width,
                  height: 8,
                  child: Center(
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      itemCount: controller.state.banner.length,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: _buildIndicator,
                    ),
                  ),
                ),
              ),
              // 轮播菜单
              Positioned(
                bottom: 8,
                child: Container(
                  width: Get.width,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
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
                            // EasyLoading.showToast("暂未开放");
                            Get.toNamed(AppRouters.mall_sale_todo);
                          },
                        ),
                        _buildSwiperMenuItem(
                          label: "积分商城",
                          imagePath: Assets.images.home.menu5.path,
                          onTap: () {
                            // EasyLoading.showToast("暂未开放");
                            Get.toNamed(AppRouters.mall_sale_points);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // 展开状态的大标题 + 搜索框
              Opacity(
                opacity: t,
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
                                  fontFamily: "PangMenZhengDao",
                                  fontSize: 18,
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
                          backgroundColor: Colors.black12,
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
              // 收起后的顶部 AppBar 样式搜索框
              if (1 - t > 0)
                Opacity(
                  opacity: 1 - t,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        if (1 - t > 0.5)
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                      ],
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Container(
                        constraints: BoxConstraints(minHeight: 100),
                        alignment: Alignment.center,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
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
                                    fontFamily: "PangMenZhengDao",
                                    fontSize: 18,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  "快递直发,省钱更省心",
                                  style: TextStyle(color: Colors.black),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            SearchInput(
                              hintText: '这些地方你来过吗',
                              backgroundColor: fromCssColor("#F5F5F5"),
                              borderColor: fromCssColor("#E5E5E5"),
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
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFlashSaleGoods() {
    return Builder(
      builder: (context) {
        if (controller.state.seckillTimeIndex == -1) {
          return SizedBox.shrink();
        }
        return Container(
          margin: EdgeInsets.only(bottom: 16),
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
                    padding: EdgeInsets.only(left: 10, top: 4),
                    width: 207,
                    height: 32,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(Assets.images.home.seckillTime.path),
                      ),
                    ),
                    child: Text.rich(
                      TextSpan(
                        text: "限时秒杀 ",
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: "PangMenZhengDao",
                        ),
                        children: [
                          TextSpan(
                            text:
                                "距离结束：${controller.state.seckillTime?[0] ?? '00'}:${controller.state.seckillTime?[1] ?? '00'}:${controller.state.seckillTime?[2] ?? '00'}",
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: "PingFangSC-Regular",
                            ),
                          ),
                        ],
                      ),
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  Spacer(),
                  GestureDetector(
                    child: Text("更多", style: TextStyle(color: Colors.grey)),
                    onTap: () {
                      Get.toNamed(AppRouters.mall_goods_flash_sale);
                    },
                  ),
                  Icon(Icons.keyboard_arrow_right_sharp, color: Colors.grey),
                ],
              ),
              // SizedBox(height: 8),
              // SizedBox(
              //   height: 111,
              //   child: Row(
              //     children: [
              //       _buildFlashSaleGoodsItem(),
              //       _buildFlashSaleGoodsItem(),
              //       _buildFlashSaleGoodsItem(),
              //       _buildFlashSaleGoodsItem(),
              //     ],
              //   ),
              // ),

              // // ),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.state.flashSaleGoods.length,
                  itemBuilder: (context, index) => SizedBox(
                    height: 120,
                    width: 83,
                    child: _buildFlashSaleGoodsItem(index),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 领券中心
  Widget _buildCouponList() {
    return Builder(
      builder: (context) {
        if (controller.state.store_coupon.isEmpty) {
          return SizedBox.shrink();
        }
        return AspectRatio(
          aspectRatio: 335 / 88,
          child: Container(
            margin: EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: AssetImage(Assets.images.home.flashSaleBg.path),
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
                          fontSize: 12,
                          fontFamily: "YouSheBiaoTiHei",
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "领取下单·享购物优惠",
                        style: TextStyle(fontSize: 11, color: Colors.white),
                      ),
                    ],
                  ),
                  SizedBox(width: 4),
                  Expanded(
                    child: GetBuilder<HomeController>(
                      builder: (context) {
                        return ListView.builder(
                          itemCount: controller.state.store_coupon.length,
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(vertical: 8),
                          itemBuilder: (context, index) =>
                              _buildCouponItem(index),
                        );
                      },
                    ),
                  ),
                  // Expanded(
                  //   child: Row(
                  //     // children: [
                  //     //   //优惠券
                  //     //   _buildCouponItem(
                  //     //     price: "￥20",
                  //     //     remark: "满127可用",
                  //     //     type: "无门槛",
                  //     //   ),
                  //     //   SizedBox(width: 8),
                  //     //   _buildCouponItem(
                  //     //     price: "￥20",
                  //     //     remark: "满127可用",
                  //     //     type: "无门槛",
                  //     //   ),
                  //     ],
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLiveData() {
    if (!authService.isLogin.value || controller.state.live_data.isEmpty) {
      return SizedBox.shrink();
    }

    return //直播专场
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
                  fontWeight: FontWeight.w600,
                  color: fromCssColor("#F35240"),
                ),
              ),
              Spacer(),
              GestureDetector(
                child: Text("查看", style: TextStyle(color: Colors.grey)),
                onTap: () => controller.toLiveList(),
              ),
              Icon(Icons.keyboard_arrow_right_sharp, color: Colors.grey),
            ],
          ),
          SizedBox(height: 8),
          // 直播专场轮播图
          Builder(
            builder: (context) {
              if (controller.state.liveBanner.isEmpty) {
                return SizedBox.shrink();
              }
              return Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 347 / 74,
                    child: Builder(
                      builder: (context) {
                        if (controller.state.liveBanner.isEmpty) {
                          return SizedBox.shrink();
                        }
                        return Swiper(
                          itemCount: controller.state.liveBanner.length,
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
                                  controller.state.liveBanner[index],
                                ),
                              ),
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
          SizedBox(height: 6),
          GetBuilder<HomeController>(
              builder: (controller) {
                return SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    itemCount: controller.state.live_data.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildLiveDataItem(index),
                    ),
                  ),
                );
              },
            )
        ],
      ),
    );
  }

  ///主页直播列表
  Widget _buildLiveDataItem(int index) {
    var item = controller.state.live_data[index];
    return GestureDetector(
      onTap: () {
        Get.toNamed(AppRouters.live_play, arguments: {'id': item['id']});
      },
      child: SizedBox(
        width: 111,
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  width: 111,
                  height: 130,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    image: DecorationImage(
                      fit: BoxFit.fill,
                      image: CachedNetworkImageProvider(item['cover_img']),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  left: 6,
                  child: Builder(
                    builder: (context) {
                      if (item['live_status'] == 101) {
                        return Assets.images.live.liveing.image(
                          width: 60,
                          height: 20,
                        );
                      } else if (item['live_status'] == 102) {
                        return Assets.images.live.jjzb.image(
                          width: 76,
                          height: 20,
                        );
                      } else if (item['live_status'] == 103) {
                        return Assets.images.live.hf.image(
                          width: 75,
                          height: 20,
                        );
                      } else {
                        return SizedBox.shrink();
                      }
                    },
                  ),
                ),
              ],
            ),
            Expanded(
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    child: Text(
                      item['name'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Spacer(),
                  Image.asset(
                    Assets.images.common.hot.path,
                    width: 16,
                    height: 16,
                  ),
                  Text(item['heat'].toString(), style: TextStyle(fontSize: 12)),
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
          image: CachedNetworkImageProvider(controller.state.banner[index]),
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
      onTap: () => onTap?.call(),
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
  Widget _buildFlashSaleGoodsItem(int index) {
    var item = controller.state.flashSaleGoods[index];
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Center(
                child: AspectRatio(
                  aspectRatio: 65 / 72,
                  child: CachedNetworkImage(
                    imageUrl: item['image'],
                    errorWidget: (context, url, error) => Errorimage(),
                  ),
                ),
              ),
              Positioned.fill(
                bottom: -10,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: Color.fromRGBO(243, 105, 105, 1),
                      borderRadius: BorderRadius.circular(100),
                    ),

                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            "￥${item['price']}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.white, fontSize: 8),
                          ),
                        ),

                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(255, 190, 84, 1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Center(
                            child: Text("抢", style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: "专享价",
                  style: TextStyle(color: Colors.red, fontSize: 8),
                  children: [
                    TextSpan(
                      text: "${item['ot_price']}",

                      style: TextStyle(
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ///构建优惠券选项
  Widget _buildCouponItem(int index) {
    var item = controller.state.store_coupon[index];
    var types = {0: '通用券', 1: '品类券', 2: '商品券', 3: '品牌券'};
    return Container(
      constraints: BoxConstraints(maxWidth: 109),
      height: 60,
      margin: EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: fromCssColor("#fff8d1"),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          SizedBox(height: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "￥${item['coupon_price']}",
                        style: TextStyle(
                          fontSize: 12,
                          color: fromCssColor("#F25B29"),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        item['title'],
                        style: TextStyle(
                          fontSize: 8,
                          color: fromCssColor("#F25B29"),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => controller.onReceiveCoupon(index),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 3, vertical: 1),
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
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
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
                types[item['type']] ?? '',
                style: TextStyle(fontSize: 10, color: fromCssColor("#A8891F")),
              ),
            ),
          ),
        ],
      ),
    );
  }

  showCategoryTopSheet() {
    showTopSheet(
      barrierDismissible: true,
      context: Get.context!,
      child: Container(
        width: Get.width,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "精选类目",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  alignment: WrapAlignment.start,
                  spacing: 10,
                  runSpacing: 12,
                  children: List.generate(
                    controller.state.goodsCategory.length,
                    (i) {
                      return IntrinsicWidth(
                        child: GestureDetector(
                          onTap: () {
                            controller.onChangeGoodsCategory(i);
                            Get.back();
                          },
                          child: CategoryTagItem(
                            label:
                                controller.state.goodsCategory[i]['cate_name'],
                            select:
                                controller.state.cid ==
                                controller.state.goodsCategory[i]['id'],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: () => Get.back(),
                  child: Text(
                    "点击收起",
                    style: TextStyle(
                      fontSize: 12,
                      color: fromCssColor("#999999"),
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
