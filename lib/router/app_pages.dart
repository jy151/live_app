import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:live/page/auth/login/controller.dart';
import 'package:live/page/auth/login/view.dart';
import 'package:live/page/auth/register/controller.dart';
import 'package:live/page/auth/register/view.dart';
import 'package:live/page/auth/reset_password/controller.dart';
import 'package:live/page/auth/reset_password/view.dart';
import 'package:live/page/auth/setting_password/controller.dart';
import 'package:live/page/auth/setting_password/view.dart';
import 'package:live/page/mall/goods/explosive_goods/controller.dart';
import 'package:live/page/mall/goods/explosive_goods/view.dart';
import 'package:live/page/mall/goods/hot_goods/controller.dart';
import 'package:live/page/mall/goods/hot_goods/view.dart';
import 'package:live/page/mall/goods/new_products/controller.dart';
import 'package:live/page/mall/goods/new_products/view.dart';
import 'package:live/page/mall/sale/points/controller.dart';
import 'package:live/page/mall/sale/points/view.dart';
import 'package:live/page/mall/sale/todo/controller.dart';
import 'package:live/page/mall/sale/todo/view.dart';
import 'package:live/page/mall/search/result/controller.dart';
import 'package:live/page/mall/search/result/view.dart';
import 'package:live/page/mall/search/view.dart';
import 'package:live/page/mall/tabs/controller.dart';
import 'package:live/page/mall/tabs/home/controller.dart';
import 'package:live/page/mall/tabs/live_list/view.dart';
import 'package:live/page/mall/tabs/shopping_cart/controller.dart';
import 'package:live/page/mall/tabs/view.dart';
import 'package:live/page/setting/about/controller.dart';
import 'package:live/page/setting/about/view.dart';
import 'package:live/page/setting/bind_phone/controller.dart';
import 'package:live/page/setting/bind_phone/view.dart';
import 'package:live/page/setting/info/controller.dart';
import 'package:live/page/setting/info/view.dart';
import 'package:live/page/setting/update_password/controller.dart';
import 'package:live/page/setting/update_password/view.dart';
import 'package:live/page/setting/view.dart';

import 'package:live/router/app_routers.dart';

class AppPages {
  static final pages = [
    GetPage(
      page: () => LoginView(),
      name: AppRouters.auth_login,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => LoginController());
      }),
    ),
    //注册
    GetPage(
      page: () => RegisterView(),
      name: AppRouters.auth_register,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => RegisterController());
      }),
    ),
    // 找回密码
    GetPage(
      page: () => ResetPasswordView(),
      name: AppRouters.auth_reset_password,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ResetPasswordController());
      }),
    ),
    // 设置密码
    GetPage(
      page: () => SettingPasswordView(),
      name: AppRouters.auth_setting_password,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SettingPasswordController());
      }),
    ),
    GetPage(
      page: () => TabsView(),
      name: AppRouters.mall_tabs,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => TabsController());
        Get.lazyPut(() => LiveListView());
        Get.lazyPut(() => ShoppingCartController());
        Get.lazyPut(() => HomeController());
      }),
    ),

    ///搜索页面
    GetPage(
      name: AppRouters.search,
      page: () => SearchView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SearchController());
      }),
    ),

    ///搜索结果页面
    GetPage(
      name: AppRouters.search_result,
      page: () => SearchResultView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SearchResultController());
      }),
    ),

    GetPage(
      name: AppRouters.setting,
      page: () => SettingView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SettingView());
      }),
    ),

    ///个人信息
    GetPage(
      name: AppRouters.setting_info,
      page: () => SettingInfoView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SettingInfoController());
      }),
    ),

    ///修改密码
    GetPage(
      name: AppRouters.setting_update_password,
      page: () => UpdatePasswordView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => UpdatePasswordController());
      }),
    ),

    ///关于我们
    GetPage(
      name: AppRouters.setting_about,
      page: () => AboutView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AboutController());
      }),
    ),

    ///绑定手机号
    GetPage(
      name: AppRouters.setting_bind_phone,
      page: () => BindPhoneView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => BindPhoneController());
      }),

    ),
    ///商品页面
    GetPage(
      name: AppRouters.mall_goods_explosive_goods,
      page: () => ExplosiveGoodsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ExplosiveGoodsController());
      }),
    ),
    GetPage(
      name: AppRouters.mall_goods_hot_goods,
      page: () => HotGoodsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => HotGoodsController());
      }),
    ),
    GetPage(
      name: AppRouters.mall_goods_new_products,
      page: () => NewProductsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => NewProductsController());
      }),
    ),
    GetPage(
      name: AppRouters.mall_sale_points,
      page: () => PointsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => PointsController());
      }),
    ),
    GetPage(
      name: AppRouters.mall_sale_todo,
      page: () => TodoView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => TodoController());
      }),
    ),  
  ];
}
