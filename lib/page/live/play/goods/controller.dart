import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/cart.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/page/mall/goods/sku/view.dart';
import 'package:live/page/live/play/cart/view.dart';
import 'package:live/page/live/play/order/view.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:live/page/live/play/cart/controller.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:live/page/live/play/order/controller.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class LivePlayGoodsController extends GetxController {
  final state = LivePlayGoodsState();
  final _logger = Logger();
  final RefreshController refreshController = RefreshController(
    initialRefresh: true,
  );

  Future<void> init(var topGoodsId, int liveId) async {
    state.topGoodsId = topGoodsId ?? -1;
    state.liveId = liveId;
    state.page = 1;
    onRefresh();

    update();
  }

  Future<void> getList() async {
    /// 获取直播间商品
    var data = await LiveApi.getLiveGoodsList(
      liveId: state.liveId,
      page: state.page,
      limit: state.limit,
      keyword: state.keyword,
    );
    _logger.d(data);
    state.list.addAll(data['list']);
    if (data['list'].length < state.limit) {
      refreshController.loadNoData();
    } else {
      refreshController.loadComplete();
    }
    update();
  }

  ///显示购物车
  void showCart() async {
    await showAppBottomSheet(
      Get.context!,
      LivePlayCartView(),
      initController: () async {
        await Get.find<LivePlayCartController>().init();
      },
    );
  }

  void onRefresh() async {
    state.page = 1;
    state.list.clear();
    await getList();
  }

  void onLoading() async {
    state.page++;
    await getList();
  }

  void toGoodsDetail(id) {
    Get.toNamed(AppRouters.mall_goods_detail, arguments: {'id': id});
  }

  void toOrder() async {
    await showAppBottomSheet(
      Get.context!,
      LivePlayOrderView(),
      initController: () async {
        await Get.find<LivePlayOrderController>().init(status: -1);
      },
    );
  }

  /// 加入购物车
  void toCart(id) async {
    try {
      var data = await showAppBottomSheet(
        Get.context!,
        SkuView(),
        initController: () {
          Get.find<SkuController>().initWith(id, '0', isCart: true);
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
}

class LivePlayGoodsState {
  var topGoodsId = -1;
  var liveId = 0;
  var list = [];

  var keyword = "";
  var page = 1;
  var limit = 10;
}
