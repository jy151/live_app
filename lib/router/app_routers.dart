class AppRouters {
  static final String init = '/init';

  //首次使用
  static final String first_use = '/first_use';
  //登录
  static final String auth_login = '/auth/login';
  //注册
  static final String auth_register = '/auth/register';
  //找回密码
  static final String auth_reset_password = '/auth/reset_password';
  //设置密码
  static final String auth_setting_password = '/auth/setting_password';

  // 商品详情
  static final String mall_goods_detail = '/mall/goods/detail';
  // 商品sku弹窗
  static final String mall_goods_sku = '/mall/goods/sku';
  // 订单确认
  static final String mall_order_confirm = '/mall/order/confirm';

  /// 售后、退款
  static final String mall_order_after_sale = '/mall/order/after_sale';

  /// 支付
  static final String mall_order_pay = '/mall/order/pay';
  // 订单历史
  static final String mall_order_history = '/mall/order/history';
  //订单详情
  static final String mall_order_detail = '/mall/order/detail';
  //订单核销
  static final String mall_order_verify = '/mall/order/verify';
  //订单退款
  static final String mall_order_refund = '/mall/order/refund';
  //订单评价
  static final String mall_order_evaluate = '/mall/order/evaluate';
  //订单物流
  static final String mall_order_express = '/mall/order/express';

  //搜索页面
  static final String search = '/search';

  //搜搜结果页面
  static final String search_result = '/search/result';

  ///===============设置页面

  static final String setting = '/setting';

  //修改密码页面
  static final String setting_update_password = '/setting/update_password';
  static final String setting_about = '/setting/about';
  //意见反馈
  static final String setting_comments = '/setting/comments';
  // 门店电话
  static final String setting_store_phone = '/setting/store_phone';
  //平台电话
  static final String setting_platform_phone = '/setting/platform_phone';

  ///=============直播
  //关注
  static final String live_follow = '/live/follow';

  ///直播播放
  static final String live_play = '/live/play';
  ///直播回放
  static final String live_playback = '/live/playback';

    ///================ 用户模块
  //个人信息
  static final String user_info = '/user/info';
  //绑定手机号
  static final String user_bind_phone = '/user/bind_phone';
  //地址管理
  static final String user_address = '/user/address';
  //余额页面
  static final String user_balance = '/user/balance';

  // 会员页面
  static final String user_member = '/user/member';

  // 新人专享
  static final String user_new_user = '/user/new_user';
  //我的优惠券
  static final String user_coupon = '/user/coupon';

  ///=============通用
  static final String common_success = '/common/success';

  //商城主页面
  static final String mall_tabs = '/mall/tabs';

  //爆款商品
  static final String mall_goods_explosive_goods =
      '/mall/goods/explosive_goods';
  //热门商品
  static final String mall_goods_hot_goods = '/mall/goods/hot_goods';
  //新品商品
  static final String mall_goods_new_products = '/mall/goods/new_products';
  //限时秒杀
  static final String mall_goods_flash_sale = '/mall/goods/flash_sale';

  // 任务大厅
  static final String mall_sale_todo = '/mall/sale/todo';

  //营销
  static final String mall_sale_points = '/mall/sale/points';

  ///=============协议
  static final String protocol = '/protocol';

  ///=============消息
  static final String setting_message = '/setting/message';

  ///=============优惠券中心
  static final String user_coupon_center = '/user/coupon/center';

  ///=============管理员
  static final String admin = '/admin';

  ///=============预览
  static final String live_preview = '/live/preview';

  ///=============扫码
  static final String common_scanner = '/common/scanner';

  ///=============福袋统计
  static final String user_lucky_list = '/user/lucky/list';

  ///=============直播红包
    static final String user_red_bag_list = '/user/red_bg/list';

  ///=============聊天
  static final String mall_chat = '/mall/chat';

  ///=============浏览记录
  static final String mall_goods_visit = '/mall/goods/visit';

  ///=============核销订单
  static final String admin_order_write_off = '/admin/order/write_off';

  ///=============积分订单
  static final String admin_order_integral = '/admin/order/integral';
}