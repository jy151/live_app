import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/cart.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class ShoppingCartController extends GetxController {
  ShoppingCartState state = ShoppingCartState();
  final Logger _logger = Logger();
  void init() {
    state.refreshController.requestRefresh();
  }

  /// 购物车列表
  Future<void> getCartList() async {
    var data = await CartApi.getCartList();
    //购物车

    /// 有效列表
    var valid = data['valid'] ?? [];
    state.valid = [];
    for (var item in valid) {
      var cart = item['cart'];
      state.valid.addAll(cart);
    }

    /// 无效列表
    var invalid = data['invalid'] ?? [];
    state.invalid = [];
    for (var item in invalid) {
      var cart = item['cart'];
      state.invalid.addAll(cart);
    }
    state.promotions = data['promotions'] ?? [];
    _logger.d("购物车数据${state.valid}");
    update();
  }

  Future<void> onRefresh() async {
    state.page = 1;
    await getCartList();
    await getGoodsList();
    state.refreshController.refreshCompleted();
  }

  Future<void> onLoading() async {
    state.page++;
    await getGoodsList();
  }

  /// 获取商品列表
  Future<void> getGoodsList() async {
    try {
      var data = await GoodsApi.getGoodsList(state.page, state.limit);
      state.goodsList.addAll(data ?? []);
      if (data.length < state.limit) {
        state.refreshController.loadNoData();
        return;
      }
      state.refreshController.loadComplete();
    } catch (e) {
      state.refreshController.loadFailed();
    }
  }

  ///
  void onSelectChanged(int id) {
    if (state.selectIds.contains(id)) {
      state.selectIds.remove(id);
    } else {
      state.selectIds.add(id);
    }
    update();
  }
}

class ShoppingCartState {
  RefreshController refreshController = RefreshController(initialRefresh: true);
  // 有效列表
  List valid = [];
  // 无效列表
  List invalid = [];

  // 优惠券列表
  List promotions = [];

  List goodsList = [];

  List selectIds = [];

  var page = 1;
  var limit = 10;
}
