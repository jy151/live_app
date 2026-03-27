import 'package:get/get.dart';
import 'package:live/page/init.dart';
import 'package:flutter/material.dart';
import 'package:live/page/admin/view.dart';
import 'package:live/page/setting/view.dart';
import 'package:live/router/app_routers.dart';
import '../page/mall/order/confirm/view.dart';
import 'package:live/page/live/play/view.dart';
import 'package:live/page/mall/chat/view.dart';
import 'package:live/service/app_service.dart';
import 'package:live/page/mall/tabs/view.dart';
import 'package:live/page/user/info/view.dart';
import 'package:live/page/live/video/view.dart';
import 'package:live/page/admin/user/view.dart';
import 'package:live/service/live_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/page/auth/login/view.dart';
import 'package:live/page/admin/share/view.dart';
import 'package:live/page/admin/controller.dart';
import 'package:live/page/live/follow/view.dart';
import 'package:live/page/mall/search/view.dart';
import 'package:live/page/user/coupon/view.dart';
import 'package:live/page/live/preview/view.dart';
import 'package:live/page/user/address/view.dart';
import 'package:live/page/user/balance/view.dart';
import 'package:live/page/setting/controller.dart';
import 'package:live/page/auth/register/view.dart';
import 'package:live/page/setting/about/view.dart';
import 'package:live/page/user/new_user/view.dart';
import 'package:live/page/common/scanner/view.dart';
import 'package:live/page/common/success/view.dart';
import 'package:live/page/mall/order/pay/view.dart';
import 'package:live/page/mall/sale/todo/view.dart';
import 'package:live/page/mall/chat/controller.dart';
import 'package:live/page/live/lucky_list/view.dart';
import 'package:live/page/setting/message/view.dart';
import 'package:live/page/user/member/view_bak.dart';
import 'package:live/page/mall/tabs/controller.dart';
import 'package:live/page/user/bind_phone/view.dart';
import 'package:live/page/user/info/controller.dart';
import 'package:live/page/live/play/controller.dart';
import 'package:live/page/live/video/controller.dart';
import 'package:live/page/mall/goods/visit/view.dart';
import 'package:live/page/admin/user/controller.dart';
import 'package:live/page/admin/goods_list/view.dart';
import 'package:live/page/setting/protocol/view.dart';
import 'package:live/page/common/first_use/view.dart';
import 'package:live/page/auth/login/controller.dart';
import 'package:live/page/mall/sale/points/view.dart';
import 'package:live/page/setting/comments/view.dart';
import 'package:live/page/live/red_bag_list/view.dart';
import 'package:live/page/admin/share/controller.dart';
import 'package:live/page/mall/search/controller.dart';
import 'package:live/page/mall/order/refund/view.dart';
import 'package:live/page/mall/order/verify/view.dart';
import 'package:live/page/mall/order/detail/view.dart';
import 'package:live/page/live/follow/controller.dart';
import 'package:live/page/mall/goods/detail/view.dart';
import 'package:live/page/user/coupon/controller.dart';
import 'package:live/page/user/member/controller.dart';
import 'package:live/page/live/preview/controller.dart';
import 'package:live/page/user/coupon/center/view.dart';
import 'package:live/page/mall/order/express/view.dart';
import 'package:live/page/mall/order/history/view.dart';
import 'package:live/page/mall/search/result/view.dart';
import 'package:live/page/user/address/controller.dart';
import 'package:live/page/user/balance/controller.dart';
import 'package:live/page/mall/order/evaluate/view.dart';
import 'package:live/page/setting/store_phone/view.dart';
import 'package:live/page/auth/register/controller.dart';
import 'package:live/page/auth/reset_password/view.dart';
import 'package:live/page/mall/tabs/live_list/view.dart';
import 'package:live/page/setting/about/controller.dart';
import 'package:live/page/user/address/detail/view.dart';
import 'package:live/page/user/new_user/controller.dart';
import 'package:live/page/common/scanner/controller.dart';
import 'package:live/page/live/play/cart/controller.dart';
import 'package:live/page/live/play/gift/controller.dart';
import 'package:live/page/mall/sale/todo/share/view.dart';
import 'package:live/page/mall/sale/todo/video/view.dart';
import 'package:live/page/mall/tabs/user/controller.dart';
import 'package:live/page/common/success/controller.dart';
import 'package:live/page/mall/goods/hot_goods/view.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:live/page/mall/order/pay/controller.dart';
import 'package:live/page/mall/sale/todo/controller.dart';
import 'package:live/page/mall/tabs/home/controller.dart';
import 'package:live/page/user/update_password/view.dart';
import 'package:live/page/live/lucky_list/controller.dart';
import 'package:live/page/live/play/micro/controller.dart';
import 'package:live/page/live/play/order/controller.dart';
import 'package:live/page/live/play/goods/controller.dart';
import 'package:live/page/mall/sale/todo/signIn/view.dart';
import 'package:live/page/setting/message/controller.dart';
import 'package:live/page/mall/goods/flash_sale/view.dart';
import 'package:live/page/mall/order/after_sale/view.dart';
import 'package:live/page/common/first_use/contrller.dart';
import 'package:live/page/mall/order/pay/status/view.dart';
import 'package:live/page/user/bind_phone/controller.dart';
import 'package:live/page/auth/setting_password/view.dart';
import 'package:live/page/user/balance/recharge/view.dart';
import 'package:live/page/mall/goods/visit/controller.dart';
import 'package:live/page/admin/goods_list/stock/view.dart';
import 'package:live/page/mall/sale/points/goods/view.dart';
import 'package:live/page/admin/goods_list/controller.dart';
import 'package:live/page/setting/protocol/controller.dart';
import 'package:live/page/setting/platform_phone/view.dart';
import 'package:live/page/mall/sale/points/controller.dart';
import 'package:live/page/setting/comments/controller.dart';
import 'package:live/page/live/red_bag_list/controller.dart';
import 'package:live/page/mall/sale/todo/question/view.dart';
import 'package:live/page/mall/sale/points/detail/view.dart';
import 'package:live/page/mall/goods/detail/reply/view.dart';
import 'package:live/page/mall/order/refund/controller.dart';
import 'package:live/page/mall/order/verify/controller.dart';
import 'package:live/page/mall/order/detail/controller.dart';
import 'package:live/page/mall/goods/detail/controller.dart';
import 'package:live/page/mall/goods/new_products/view.dart';
import 'package:live/page/user/balance/withdrawal/view.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/user/coupon/center/controller.dart';
import 'package:live/page/user/info/cancel_account/view.dart';
import 'package:live/page/mall/order/express/controller.dart';
import 'package:live/page/mall/order/refund/reason/view.dart';
import 'package:live/page/mall/order/history/controller.dart';
import 'package:live/page/mall/order/confirm/controller.dart';
import 'package:live/page/mall/search/result/controller.dart';
import 'package:live/page/admin/goods_list/integral/view.dart';
import 'package:live/page/live/play/lucky_bag/controller.dart';
import 'package:live/page/mall/order/evaluate/controller.dart';
import 'package:live/page/user/address/select/controller.dart';
import 'package:live/page/setting/store_phone/controller.dart';
import 'package:live/page/auth/reset_password/controller.dart';
import 'package:live/page/user/address/detail/controller.dart';
import 'package:live/page/admin/order/integral_order/view.dart';
import 'package:live/page/mall/sale/todo/share/controller.dart';
import 'package:live/page/mall/sale/todo/video/controller.dart';
import 'package:live/page/mall/goods/explosive_goods/view.dart';
import 'package:live/page/mall/goods/hot_goods/controller.dart';
import 'package:live/page/user/update_password/controller.dart';
import 'package:live/page/admin/order/write_off_order/view.dart';
import 'package:live/page/mall/sale/todo/signIn/controller.dart';
import 'package:live/page/mall/goods/flash_sale/controller.dart';
import 'package:live/page/user/member/view.dart' hide MemberView;
import 'package:live/page/mall/order/after_sale/controller.dart';
import 'package:live/page/mall/order/pay/status/controller.dart';
import 'package:live/page/auth/setting_password/controller.dart';
import 'package:live/page/user/balance/recharge/controller.dart';
import 'package:live/page/admin/goods_list/stock/controller.dart';
import 'package:live/page/mall/sale/points/goods/controller.dart';
import 'package:live/page/mall/goods/detail/reply/controler.dart';
import 'package:live/page/mall/order/after_sale/detail/view.dart';
import 'package:live/page/setting/platform_phone/controller.dart';
import 'package:live/page/user/balance/recharge/method/view.dart';
import 'package:live/page/mall/sale/todo/question/controller.dart';
import 'package:live/page/mall/sale/points/detail/controller.dart';
import 'package:live/page/mall/goods/new_products/controller.dart';
import 'package:live/page/mall/tabs/shopping_cart/controller.dart';
import 'package:live/page/user/balance/withdrawal/controller.dart';
import 'package:live/page/user/info/cancel_account/controller.dart';
import 'package:live/page/mall/order/refund/reason/controller.dart';
import 'package:live/page/user/coupon/order_coupon/controller.dart';
import 'package:live/page/mall/tabs/all_goods/cart/controller.dart';
import 'package:live/page/admin/goods_list/integral/controller.dart';
import 'package:live/page/mall/tabs/live_list/start/controller.dart';
import 'package:live/page/admin/order/integral_order/controller.dart';
import 'package:live/page/mall/sale/points/goods/sku/controller.dart';
import 'package:live/page/user/info/cancel_account/confirm/view.dart';
import 'package:live/page/mall/goods/explosive_goods/controller.dart';
import 'package:live/page/user/balance/consumption_history/view.dart';
import 'package:live/page/admin/order/write_off_order/controller.dart';
import 'package:live/page/mall/order/after_sale/detail/controller.dart';
import 'package:live/page/user/balance/recharge/method/controller.dart';
import 'package:live/page/mall/tabs/shopping_cart/coupons/controller.dart';
import 'package:live/page/user/info/cancel_account/confirm/controller.dart';
import 'package:live/page/user/balance/consumption_history/controller.dart';
import 'package:live/page/mall/order/after_sale/detail/return_goods/view.dart';
import 'package:live/page/mall/order/after_sale/detail/return_goods/controller.dart';


class AppPages {
  static List<GetPage> getPages() {
    //给每个页面都配置上全局拦截
    return setGlobalInterceptor(_pages);
  }

  static List<GetPage> setGlobalInterceptor(List<GetPage> pages) {
    return pages.map((page) {
      List<GetMiddleware> middlewares = page.middlewares ?? [];
      // 避免重复添加
      if (!middlewares.any((m) => m is GlobalInterceptor)) {
        middlewares = [GlobalInterceptor(), ...middlewares];
      }
      return GetPage(
        name: page.name,
        page: page.page,
        title: page.title,
        binding: page.binding,
        bindings: page.bindings,
        children: page.children,
        middlewares: middlewares,
        participatesInRootNavigator: page.participatesInRootNavigator,
        fullscreenDialog: page.fullscreenDialog,
        curve: page.curve,
        customTransition: page.customTransition,
        gestureWidth: page.gestureWidth,
        maintainState: page.maintainState,
        opaque: page.opaque,
        parameters: page.parameters,
        popGesture: page.popGesture,
        preventDuplicates: page.preventDuplicates,
        transition: page.transition,
        transitionDuration: page.transitionDuration,
        unknownRoute: page.unknownRoute,
      );
    }).toList();
  }

  static final _pages = [
    GetPage(page: () => InitPage(), name: AppRouters.init),
    GetPage(
      page: () => FirstUseView(),
      name: AppRouters.first_use,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => FirstUseController());
      }),
    ),

    GetPage(
      middlewares: [GlobalInterceptor(),AuthMiddleware()],
      page: () => MessageView(),
      name: AppRouters.setting_message,
      
      binding: BindingsBuilder(() {
        Get.lazyPut(() => MessageController());
      }),
    ),
    GetPage(
      middlewares: [GlobalInterceptor()],
      page: () => LoginView(),
      name: AppRouters.auth_login,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => LoginController());
      }),
    ),
    //注册
    GetPage(
      middlewares: [GlobalInterceptor()],
      page: () => RegisterView(),
      name: AppRouters.auth_register,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => RegisterController());
      }),
    ),
    // 找回密码
    GetPage(
      middlewares: [GlobalInterceptor()],
      page: () => ResetPasswordView(),
      name: AppRouters.auth_reset_password,
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ResetPasswordController());
      }),
    ),
    // 设置密码
    GetPage(
      middlewares: [GlobalInterceptor()],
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
        Get.lazyPut(() => UserController());
        Get.lazyPut(() => SkuController());
        Get.lazyPut(() => CouponsController());
        Get.lazyPut(() => AllGoodsCartController());
        Get.lazyPut(() => LiveListStartController());
      }),
      middlewares: [FirstUseMiddleware(), GlobalInterceptor()],
    ),

    ///搜索页面
    GetPage(
      name: AppRouters.search,
      page: () => SearchView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AppSearchController());
      }),
      middlewares: [GlobalInterceptor()],
    ),

    ///搜索结果页面
    GetPage(
      name: AppRouters.search_result,
      page: () => SearchResultView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SearchResultController());
      }),
      middlewares: [GlobalInterceptor()],
    ),

    GetPage(
      name: AppRouters.setting,
      page: () => SettingView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SettingController());
      }),
      middlewares: [AuthMiddleware(), GlobalInterceptor()],
    ),

    ///个人信息
    GetPage(
      name: AppRouters.user_info,
      page: () => SettingInfoView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SettingInfoController());
      }),
      middlewares: [GlobalInterceptor()],
      children: [
        GetPage(
          name: "/cancel_account",
          page: () => CancelAccountView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => CancelAccountController());
          }),
          children: [
            GetPage(
              name: "/confirm",
              page: () => CancelAccountConfirmView(),
              binding: BindingsBuilder(() {
                Get.lazyPut(() => CancelAccountConfirmController());
              }),
            ),
          ],
        ),
      ],
    ),

    /// 优惠券中心
    GetPage(
      middlewares: [AuthMiddleware()],
      name: AppRouters.user_coupon_center,
      page: () => CouponCenterView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CouponCenterController());
      }),
    ),
    GetPage(
      name: AppRouters.protocol,
      page: () => ProtocolView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ProtocolController());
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
    // 门店电话
    GetPage(
      name: AppRouters.setting_store_phone,
      page: () => StorePhoneView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => StorePhoneController());
      }),
      middlewares: [AuthMiddleware()],
    ),
    //平台电话
    GetPage(
      name: AppRouters.setting_platform_phone,
      page: () => PlatformPhoneView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => PlatformPhoneController());
      }),
      middlewares: [AuthMiddleware()],
    ),

    ///绑定手机号
    GetPage(
      name: AppRouters.user_bind_phone,
      page: () => BindPhoneView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => BindPhoneController());
      }),
    ),

    ///地址管理
    GetPage(
      name: AppRouters.user_address,
      page: () => AddressView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AddressController());
      }),
      children: [
        ///地址详情
        GetPage(
          name: "/detail",
          page: () => AddressDetailView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => AddressDetailController());
          }),
        ),
      ],
      middlewares: [AuthMiddleware()],
    ),

    GetPage(
      name: AppRouters.common_scanner,
      page: () => ScannerView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ScannerController());
      }),
    ),

    ///余额
    GetPage(
      name: AppRouters.user_balance,
      page: () => BalanceView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => BalanceController());
      }),
      middlewares: [AuthMiddleware()],
      children: [
        /// 消费记录
        GetPage(
          name: "/consumption_history",
          page: () => ConsumptionHistoryView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => ConsumptionHistoryController());
          }),
        ),

        /// 充值
        GetPage(
          name: "/recharge",
          page: () => RechargeView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => RechargeController());
          }),
          children: [
            GetPage(
              name: "/method",
              page: () => RechargeMethodView(),
              binding: BindingsBuilder(() {
                Get.lazyPut(() => RechargeMethodController());
              }),
            ),
          ],
        ),

        /// 提现
        GetPage(
          name: "/withdrawal",
          page: () => WithdrawalView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => WithdrawalController());
          }),
        ),
      ],
    ),

    /// 意见反馈
    GetPage(
      name: AppRouters.setting_comments,
      page: () => CommentsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CommentsController());
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRouters.user_lucky_list,
      page: () => LuckyListView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => LuckyListController());
      }),
    ),

    ///关注页面
    GetPage(
      name: AppRouters.live_follow,
      page: () => FollowView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => FollowController());
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRouters.live_play,
      page: () => LivePlayerView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => LivePlayController());
        Get.lazyPut(() => LivePlayGiftController());
        Get.lazyPut(() => LivePlayCartController());
        Get.lazyPut(() => LivePlayGoodsController());
        Get.lazyPut(() => LivePlayOrderController());
   
        Get.lazyPut(() => SkuController());
        Get.lazyPut(() => LivePlayMicroController());
      }),
    ),

    /// 成功页面
    GetPage(
      name: AppRouters.common_success,
      page: () => SuccessView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => SuccessController());
      }),
    ),

    ///商品详情
    GetPage(
      name: AppRouters.mall_goods_detail,
      page: () => GoodsDetailView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => GoodsDetailController());
        Get.lazyPut(() => SkuController());
        Get.lazyPut(() => AllGoodsCartController());
      }),
      children: [
        GetPage(
          name: "/reply",
          page: () => ReplyView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => ReplyController());
          }),
        ),
      ],
    ),

    /// 订单确认
    GetPage(
      name: AppRouters.mall_order_confirm,
      page: () => OrderConfirmView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => OrderConfirmController());
        Get.lazyPut(() => AddressSelectController());
        Get.lazyPut(() => OrderCouponController());
      }),
    ),

    ///订单详情
    GetPage(
      name: AppRouters.mall_order_detail,
      page: () => OrderDetailView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => OrderDetailController());
      }),
      children: [
        GetPage(
          name: "/reason",
          page: () => OrderRefundReasonView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => OrderRefundReasonController());
          }),
        ),
      ],
    ),

    ///订单核销
    GetPage(
      name: AppRouters.mall_order_verify,
      page: () => OrderVerifyView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => OrderVerifyController());
      }),
    ),

    /// 售后
    GetPage(
      name: AppRouters.mall_order_after_sale,
      page: () => AfterSaleView(),
      middlewares: [AuthMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AfterSaleController());
      }),
      children: [
        GetPage(
          name: "/detail",
          page: () => AfterSalesDetailView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => AfterSalesDetailController());
          }),
          children: [
            GetPage(
              name: "/return_goods",
              page: () => ReturnGoodsView(),
              binding: BindingsBuilder(() {
                Get.lazyPut(() => ReturnGoodsController());
              }),
            ),
          ],
        ),
      ],
    ),

    ///订单物流
    GetPage(
      name: AppRouters.mall_order_express,
      page: () => OrderExpressView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => OrderExpressController());
      }),
    ),

    ///订单评价
    GetPage(
      name: AppRouters.mall_order_evaluate,
      page: () => OrderEvaluateView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => OrderEvaluateController());
      }),
    ),
    GetPage(
      name: AppRouters.mall_order_refund,
      page: () => OrderRefundView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => OrderRefundController());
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
      name: AppRouters.mall_goods_flash_sale,
      page: () => FlashSaleView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => FlashSaleController());
      }),
    ),
    GetPage(
      name: AppRouters.mall_sale_points,
      page: () => PointsView(),
      middlewares: [AuthMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(() => PointsController());
      }),
      children: [
        GetPage(
          name: "/detail",
          page: () => PointsDetailView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => PointsDetailController());
          }),
        ),
      ],
    ),

    GetPage(
      name: AppRouters.mall_sale_todo,
      page: () => TodoView(),
      middlewares: [AuthMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(() => TodoController());
      }),
      children: [
        GetPage(
          name: "/question",
          page: () => QuestionView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => QuestionController());
          }),
        ),
        //签到
        GetPage(
          name: "/signIn",
          page: () => SignInView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => SignInController());
          }),
        ),
        GetPage(
          name: "/video",
          page: () => SaleTodoVideoView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => SaleTodoVideoController());
          }),
        ),
        GetPage(
          name: "/share",
          page: () => TodoShareView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => TodoShareController());
          }),
        ),
      ],
    ),

    ///会员中心
    GetPage(
      name: AppRouters.user_member,
      page: () => MemberView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => MemberController());
      }),
      middlewares: [AuthMiddleware()],
    ),

    /// 新人专享
    GetPage(
      name: AppRouters.user_new_user,
      page: () => NewUserView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => NewUserController());
      }),
      middlewares: [AuthMiddleware()],
    ),

    /// 我的优惠券
    GetPage(
      name: AppRouters.user_coupon,
      page: () => CouponView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => CouponController());
      }),
      middlewares: [AuthMiddleware()],
    ),

    /// 支付
    GetPage(
      name: AppRouters.mall_order_pay,
      page: () => PayView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => PayController());
      }),
      children: [
        GetPage(
          name: '/status',
          page: () => PayStatusView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => PayStatusController());
          }),
        ),
      ],
    ),
    GetPage(
      name: AppRouters.mall_order_history,
      page: () => OrderHistoryView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => OrderHistoryController());
      }),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRouters.admin,
      page: () => AdminView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => AdminController());
      }),
      children: [
        GetPage(
          name: "/order/write_off",
          page: () => WriteOffOrderView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => WriteOffOrderController());
          }),
        ),
        GetPage(
          name: "/order/integral",
          page: () => IntegralOrderView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => IntegralOrderController());
          }),
        ),
        GetPage(
          name: "/user",
          page: () => AdminUserView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => AdminUserController());
          }),
        ),
        GetPage(
          name: "/share",
          page: () => AdminShareView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => AdminShareController());
          }),
        ),
        GetPage(
          name: "/goods_list",
          page: () => AdminGoodsListView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => AdminGoodsListController());
          }),
          children: [
            GetPage(
              name: "/integral",
              page: () => AdminGoodsIntegralView(),
              binding: BindingsBuilder(() {
                Get.lazyPut(() => AdminGoodsIntegralController());
              }),
            ),
            GetPage(
              name: "/stock",
              page: () => AdminGoodsStockView(),
              binding: BindingsBuilder(() {
                Get.lazyPut(() => AdminGoodsStockController());
              }),
            ),
          ],
        ),
        GetPage(
          name: "/goods",
          page: () => PointsGoodsView(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => PointsGoodsController());
            Get.lazyPut(() => PointsGoodsSkuController());
          }),
        ),
      ],
    ),

    /// 预览
    GetPage(
      name: AppRouters.live_preview,
      page: () => LivePreviewView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => LivePreviewController());
      }),
    ),
    GetPage(
      middlewares: [AuthMiddleware()],
      name: AppRouters.mall_goods_visit,
      page: () => VisitView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => VisitController());
      }),
    ),


    GetPage( 
      
      name: AppRouters.user_red_bag_list,
      page: () => RedBagListView(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => RedBagListController());
      }),
      middlewares: [AuthMiddleware()],
    ),

    GetPage( 
      name: AppRouters.mall_chat,
      page: () => ChatView(), 
      middlewares: [AuthMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(() => ChatController());
      }),
    ),
    GetPage( 
      name: AppRouters.live_playback,
      page: () => LiveVideoView(), 
      middlewares: [AuthMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(() => LiveVideoController());
      }),
    ),
  ];
}

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthService>();
    if (!auth.isLogin.value) {
      return RouteSettings(name: AppRouters.auth_login);
    }
    return null; // 放行
  }


}

//初次使用中间件
class FirstUseMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final appService = Get.find<AppService>();
    if (appService.isFirstUse()) {
      return RouteSettings(name: AppRouters.first_use);
    }
    return null; // 放行
  }
}

//全局拦截器
class GlobalInterceptor extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    // 返回页面必须先关闭EasyLoading
    EasyLoading.dismiss();
    return null;
  }
  
}
