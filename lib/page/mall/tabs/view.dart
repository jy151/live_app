import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:live/gen/assets.gen.dart';
import 'package:live/page/mall/tabs/home/view.dart';
import 'package:live/page/mall/tabs/user/view.dart';
import 'package:live/page/mall/tabs/controller.dart';
import 'package:live/page/mall/tabs/live_list/view.dart';
import 'package:live/page/mall/tabs/all_goods/view.dart';
import 'package:live/page/mall/tabs/shopping_cart/view.dart';

///首页导航页面
class TabsView extends GetView<TabsController> {
  const TabsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        onPageChanged: controller.onPageChanged,
        controller: controller.pageController,
        children: [
          HomeView(),
          AllGoodsView(),
          // LiveListView(),
          ShoppingCartView(),
          UserView(),
        ],
      ),
      bottomNavigationBar: GetBuilder<TabsController>(
        builder: (context) {
          return BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            onTap: controller.changeTab,
            currentIndex: controller.state.tabIndex,
            selectedItemColor: Colors.black,
            selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            unselectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            unselectedItemColor: Color(0xff666666),
            items: [
              BottomNavigationBarItem(
                icon: Image.asset(
                  Assets.images.tabs.home.path,
                  width: 24,
                  height: 24,
                ),
                activeIcon: Image.asset(
                  Assets.images.tabs.homeSelect.path,
                  width: 24,
                  height: 24,
                ),
                label: "主页",
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  Assets.images.tabs.allGoods.path,
                  width: 24,
                  height: 24,
                ),
                activeIcon: Image.asset(
                  Assets.images.tabs.allGoodsSelect.path,
                  width: 24,
                  height: 24,
                ),
                label: "全部商品",
              ),
              // BottomNavigationBarItem(
              //   icon: Image.asset(
              //     Assets.images.tabs.live.path,
              //     width: 24,
              //     height: 24,
              //   ),
              //   activeIcon: Image.asset(
              //     Assets.images.tabs.liveSelect.path,
              //     width: 24,
              //     height: 24,
              //   ),
              //   label: "直播专场",
              // ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  Assets.images.tabs.cart.path,
                  width: 24,
                  height: 24,
                ),
                activeIcon: Image.asset(
                  Assets.images.tabs.cartSelect.path,
                  width: 24,
                  height: 24,
                ),
                label: "购物车",
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  Assets.images.tabs.user.path,
                  width: 24,
                  height: 24,
                ),
                activeIcon: Image.asset(
                  Assets.images.tabs.userSelect.path,
                  width: 24,
                  height: 24,
                ),
                label: "我的",
              ),
            ],
          );
        },
      ),
    );
  }
}
