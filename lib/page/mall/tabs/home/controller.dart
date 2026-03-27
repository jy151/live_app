import 'dart:async';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/wigets/view.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/api/store/common.dart';
import 'package:live/api/store/seckill.dart';
import 'package:live/api/store/coupons.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/service/live_service.dart';
import 'package:live/service/user_service.dart';
import 'package:live/page/mall/tabs/controller.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter/src/widgets/scroll_controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class HomeController extends GetxController {
  HomeState state = HomeState();
  final UserService userService = Get.find<UserService>();
  final AuthService authService = Get.find<AuthService>();
  RefreshController refreshController = RefreshController(initialRefresh: true);
  final Logger _logger = Logger();
  var scrollController = ScrollController();

  @override
  void onInit() async {
    super.onInit();
  }

  void onSwiperIndexChanged(int index) {
    state.swiperIndex = index;
    update();
  }

  void onChangeLiveSwiperIndex(int index) {
    state.liveSwiperIndex = index;
    update();
  }

  ///刷新
  Future<void> onRefresh() async {
    try {
      state.page = 1;
      state.goodsList = [];
      await getHomeData();
      await getGoodsCategory();
      await getGoodsList();
      await getSeckillTime();
      refreshController.refreshCompleted();
    } catch (e) {
      refreshController.refreshFailed();
      showError(e.toString(), "刷新失败");
    }
  }

  Future<void> getSeckillTime() async {
    var data = await StoreSeckillApi.getIndex();
    var seckillTime = data['seckillTime'] ?? [];
    var seckillTimeIndex = data['seckillTimeIndex'] ?? 0;
    // if (seckillTimeIndex == -1) {
    //   return;
    // }

    // var timeItem = seckillTime[seckillTimeIndex];
    state.flashSaleGoods = await StoreSeckillApi.getList(1, 1, 10);

    state.seckillTimeIndex = seckillTimeIndex;
    // var stop = seckillTime[seckillTimeIndex]['stop'];
    // state.timer = Timer.periodic(Duration(seconds: 1), (timer) {
    //   state.seckillTime =
    //       countdown(DateTime.fromMillisecondsSinceEpoch(stop * 1000)) ??
    //       ['00', '00', '00'];
    //   update();
    // });
  }

  ///倒计时
  List<String>? countdown(DateTime time) {
    var now = DateTime.now();
    var diff = time.difference(now);
    if (diff.isNegative) {
      return null;
    }
    var hours = diff.inHours;
    var minutes = diff.inMinutes % 60;
    var seconds = diff.inSeconds % 60;
    return [
      hours.toString().padLeft(2, '0'),
      minutes.toString().padLeft(2, '0'),
      seconds.toString().padLeft(2, '0'),
    ];
  }

  Future<void> getHomeData() async {
    // 主页轮播

    var indexData = await CommonApi.getIndexData();
    state.banner = indexData["index_carousel"];
    state.liveBanner = indexData['live_carousel'];
    state.store_coupon = indexData['store_coupon'];
    //秒杀 
    // state.flashSaleGoods = indexData['miaosha'];
    if (authService.isLogin.value) {
      state.live_data = await LiveApi.getLiveList(
        1,
        10,
        live_status: 100,
        class_id: 100,
      );
    }

    update();
  }

  Future<void> getGoodsCategory() async {
    state.goodsCategory = await GoodsApi.getGoodsCategory();
    state.goodsCategory.insert(0, {'cate_name': '全部', 'id': 0});
    update();
  }

  /// 切换商品分类
  void onChangeGoodsCategory(int index) async {
    state.cid = state.goodsCategory[index]['id'];
    state.page = 1;
    state.goodsList = [];
    await getGoodsList();

    update();
    //下拉到底部

    // await Future.delayed(Duration(milliseconds: 500), () {
    //   scrollController.animateTo(
    //     scrollController.position.maxScrollExtent,
    //     duration: Duration(milliseconds: 300),
    //     curve: Curves.easeInOut,
    //   );
    // });
  }

  void onReceiveCoupon(int index) async {
    try {
      if (!authService.isLogin.value) {
        Get.toNamed(AppRouters.auth_login);
        return;
      }
      EasyLoading.show(status: "领取中...");
      var item = state.store_coupon[index];
      await CouponsApi.receiveCoupons(item['id']);
      EasyLoading.showSuccess("领取成功");
      refreshController.requestRefresh();
    } catch (e) {
      showError(e, "领取失败");
    }
  }

  Future<void> getGoodsList() async {
    var data = await GoodsApi.getGoodsList(
      state.page,
      state.limit,
      cid: state.cid,
      storeId: userService.user.value.belongStoreId,
    );
    state.goodsList.addAll(data);
    update();
  }

  void toLiveList() {
    TabsController tabController = Get.find();
    tabController.changeTab(2);
  }

  @override
  void onClose() {
    state.timer?.cancel();
    super.onClose();
  }

  void toGoodsDetailSeckill(int id, int activityId, var timeId, int seckillId) {
    Get.toNamed(
      AppRouters.mall_goods_detail,
      arguments: {
        'id': id,
        'isSeckill': true,
        'activityId': activityId,
        'timeId': timeId,
        'seckillId': seckillId,
      },
    );
  }



    void toLivePlay(item) async {
      if (item['live_status'] != 101 && item['live_status'] != 103) {
      EasyLoading.showToast('主播未开播或直播已结束');
      return;
    }

    if (item['live_status'] == 103) {
      Get.toNamed(AppRouters.live_playback, arguments: {'url': item['url'],'name': item['name']});
      return;
    }
    if (item['is_encryption'] == 1) {
      var password = "";
      var res = await showCustomConfirmDialog<bool>(
        context: Get.context!,
        title: "请输入密码",
        content: TextField(
          onChanged: (value) {
            password = value;
          },

          decoration: InputDecoration(
            hintText: '请输入密码',
            border: InputBorder.none,
            filled: true,
            fillColor: Colors.grey[200],
            contentPadding: EdgeInsets.all(10),
          ),
        ),
        onConfirm: () {
          Get.back(result: password == item['password']);
        },
      );
      if (res == null) {
        return;
      }

      if (res == false) {
        EasyLoading.showToast('密码错误');
        return;
      }
    }

    var isMic = item['voice_chat'];

    Get.toNamed(
      AppRouters.live_play,
      arguments: {
        'id': item['id'],
        "channelProfile": "interactive_live",
        'isMic': isMic==1?true:false,
        'isAnchor': false,
      },
    );
  }
}

class HomeState {
  //顶部轮播图指示器
  int swiperIndex = 0;
  //直播专场轮播图指示器
  int liveSwiperIndex = 0;
  //分类列表 Id
  List banner = [];

  List liveBanner = [];

  List goodsCategory = [];

  List store_coupon = [];

  List flashSaleGoods = [];

  // 直播数据
  List live_data = [];

  List goodsList = [];

  var page = 1;

  var limit = 10;

  var cid = 0;

  List<String>? seckillTime = ['00', '00', '00'];

  var timer;

  var seckillTimeIndex = -1;
}
