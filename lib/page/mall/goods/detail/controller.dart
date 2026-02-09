import 'dart:async';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/cart.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/reply.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/page/mall/goods/sku/view.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:live/page/mall/tabs/all_goods/cart/view.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/mall/tabs/all_goods/cart/controller.dart';

class GoodsDetailController extends GetxController {
  var state = GoodsDetailState();
  final UserService userService = Get.find<UserService>();
  final _logger = Logger();

  Timer? skillTimer;
  @override
  void onInit() async {
    if (Get.arguments == null) {
      EasyLoading.showError("获取商品数据失败");
      Get.back();
      return;
    }
    state.id = Get.arguments['id'];
    state.isSeckill = Get.arguments['isSeckill'] ?? false;
    state.activityId = Get.arguments['activityId'] ?? 0;
    state.timeId = Get.arguments['timeId'] ?? [];
    state.seckillId = Get.arguments['seckillId'] ?? 0;

    if (state.isSeckill) {
      await getSeckillDetail();
    } else {
      await getGoodsDetail();
    }
    await getReplyList();
    super.onInit();
  }

  Future<void> getSeckillDetail() async {
    try {
      EasyLoading.show(status: "加载商品信息...");
      var data = await GoodsApi.getSeckillDetail(
        state.seckillId,
        timeId: state.timeId,
      );
      _logger.d(data);
      state.productValue = data['productValue'] ?? {};
      state.productAttr = data['productAttr'] ?? [];
      state.storeInfo = data['storeInfo'] ?? {};
      state.replyCount = data['replyCount'] ?? 0;
      state.sliderImage = data['storeInfo']['images'] ?? [];
      state.last_time = int.parse(data['storeInfo']['stop_time']);
      state.status = data['storeInfo']['status'];
      skillTimer = Timer.periodic(Duration(seconds: 1), (timer) {
        int timestampSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;

        var seconds = state.last_time - timestampSeconds;

        var countdown = formatTimestampToHMS(seconds);
        state.countdown.value =
            "${countdown[0]}:${countdown[1]}:${countdown[2]}";
      });
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "商品加载失败");
    }
  }

  ///获取商品详情
  Future<void> getGoodsDetail() async {
    try {
      EasyLoading.show(status: "加载商品信息...");
      var data = await GoodsApi.getGoodsDetail(
        state.id,
        storeId: userService.user.value.belongStoreId,
      );
      state.productValue = data['productValue'] ?? {};
      state.productAttr = data['productAttr'] ?? [];
      state.storeInfo = data['storeInfo'] ?? {};
      state.replyCount = data['replyCount'] ?? 0;
      state.sliderImage = data['storeInfo']['slider_image'] ?? [];
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "商品加载失败");
    }
  }

  /// 获取评论
  Future<void> getReplyList() async {
    try {
      EasyLoading.show(status: "加载评论...");
      state.replyList =
          await ReplyApi.getReplyList(1, 2, goodsId: state.id) ?? [];
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "评论加载失败");
    }
  }

  void setPrice() {}

  //选择图片和sku 内容
  void selectSkuImage(dynamic key, dynamic value) async {
    //设置 SKU 价格 和原价
    state.skuPrice = value['price'] ?? '0.00';
    state.skuOtPrice = value['ot_price'] ?? '0.00';
    state.skuSales = value['sales'] ?? 0;
    state.skuImage = value['image'] ?? '';
    state.selectType = 2;
    update();
  }

  void changeSelectType(int i) {
    state.selectType = i;
    update();
  }

  void confirmBuy() async {
    var data = await showAppBottomSheet<Map<String, dynamic>>(
      Get.context!,
      SkuView(),
      initController: () async {
        await Get.find<SkuController>().initWith(
          state.isSeckill ? state.seckillId : state.id,
          state.isSeckill ? '1' : '0',
          isCart: false,
          time_id: state.timeId,
        );
      },
    );
    // 确认订单
    if (data != null) {
      var result = await CartApi.addCart(
        productId: state.id.toString(),
        cartNum: data['num'],
        deliveryType: "1",
        seckillId: state.seckillId,
        newAdd: 1,

        uniqueId: data['sku']['unique'],
      );
      //进入确认页面
      Get.toNamed(
        AppRouters.mall_order_confirm,
        arguments: {'cartId': result['cartId'], 'new': 1},
      );
    }
  }

  void addCart() async {
    try {
      var data = await showAppBottomSheet(
        Get.context!,
        SkuView(),
        initController: () {
          Get.find<SkuController>().initWith(
            state.isSeckill ? state.seckillId : state.id,
            state.isSeckill ? '1' : '0',
            isCart: true,
          );
        },
      );
      EasyLoading.show(status: "添加购物车中...");
      if (data != null && (data as Map)['sku'] != null) {
        var sku = data['sku'];
        var productId = data['product_id'];
        var unique = sku['unique'];
        var num = data['num'] ?? 1;
        await CartApi.setCartNumV2(
          productId: productId,
          num: num,
          type: 1,
          unique: unique,
        );
      }
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "添加购物车失败");
    }
  }

  void toCart() async {
    await showAppBottomSheet(
      Get.context!,
      AllGoodsCartView(),
      initController: () {
        Get.find<AllGoodsCartController>().init();
      },
    );
  }

  void toReply() {
    Get.toNamed(
      "${AppRouters.mall_goods_detail}/reply",
      arguments: {'id': state.id},
    );
  }

  void toChat() {
    Get.toNamed(AppRouters.mall_chat, arguments: {'productId': state.id});
  }

  @override
  void onClose() {
    // TODO: implement onClose

    skillTimer?.cancel();
    super.onClose();
  }
}

class GoodsDetailState {
  late int id;

  var productValue = {}; //SKU
  var storeInfo = {}; //SKU
  var sliderImage = []; //主轮播
  var productAttr = []; //sku 列表

  var skuImage = ""; //当前选择的 sku 图片
  var skuPrice = "0.00"; //当前选择的 sku 价格
  var skuOtPrice = "0.00"; //当前选择的 sku 原价
  var skuSales = 0; //当前选择的 sku 已售

  var selectType = 1; //1:主商品 2：SKU
  var replyCount = 0; //评论数

  var replyList = []; //评论列表
  var isSeckill = false; //是否是秒杀商品
  var activityId = 0; //秒杀活动id
  var timeId = []; //秒杀时间id
  ///第一个 sku
  var seckillId = 0;

  var last_time = 0;

  var status = 0;

  var countdown = "00:00:00".obs; //秒杀时间
  dynamic get firstSku {
    var arr = [];
    for (var item in productAttr) {
      arr.add(item['attr_values'][0]);
    }
    if (arr.isEmpty) {
      return {};
    }
    return productValue[arr.join(',')];
  }
}
