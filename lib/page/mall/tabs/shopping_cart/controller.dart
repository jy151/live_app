import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/cart.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/page/mall/goods/sku/view.dart';
import 'package:live/page/mall/goods/sku/controller.dart';
import 'package:pull_to_refresh/src/smart_refresher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/mall/tabs/shopping_cart/coupons/view.dart';
import 'package:live/page/mall/tabs/shopping_cart/coupons/controller.dart';

class ShoppingCartController extends GetxController {
  ShoppingCartState state = ShoppingCartState();
  final Logger _logger = Logger();
  final AuthService authService = Get.find<AuthService>();
  final UserService userService = Get.find<UserService>();
  void init() {
    state.refreshController.requestRefresh();
  }

  /// 购物车列表
  Future<void> getCartList() async {
    var validdata = await CartApi.getCartList(
      1,
      9999,
      storeId: userService.user.value.belongStoreId,
    );
    //购物车

    /// 有效列表
    var valid = validdata['valid'] ?? [];
    state.valid = [];
    for (var item in valid) {
      var cart = item['cart'];
      state.valid.addAll(cart);
    }
    var invaliddata = await CartApi.getCartList(
      1,
      9999,
      status: 0,
      storeId: userService.user.value.belongStoreId,
    );

    /// 无效列表
    state.invalid = invaliddata['invalid'] ?? [];
    state.promotions = invaliddata['promotions'] ?? [];
    _logger.d("购物车数据${state.valid}");
    _logger.d("失效数据${invaliddata['invalid']}");
    update(["goods_list", "invalid_list", "valid_list"]);
  }

  Future<void> onRefresh() async {
    try {
      state.page = 1;
      state.goodsList = [];
      await getGoodsList();
      if (authService.isLogin.value) {
        await getCartList();
        await getCartCompute();
      }

      state.refreshController.refreshCompleted();
    } catch (e) {
      state.refreshController.refreshFailed();
      showError(e, "刷新失败");
    }
  }

  Future<void> onLoading() async {
    state.page++;
    await getGoodsList();
  }

  /// 获取商品列表
  Future<void> getGoodsList() async {
    try {
      var data = await GoodsApi.getGoodsList(
        state.page,
        state.limit,
        storeId: userService.user.value.belongStoreId,
      );
      state.goodsList.addAll(data ?? []);
      if (data.length < state.limit) {
        state.refreshController.loadNoData();
      } else {
        state.refreshController.loadComplete();
      }
      update();
    } catch (e) {
      state.refreshController.loadFailed();
      update();
    }
  }

  /// 选择商品
  Future<void> onSelectChanged(int id) async {
    try {
      _logger.d("选择商品${id}");
      if (state.selectIds.contains(id)) {
        state.selectIds.remove(id);
        state.selectAll = false;
      } else {
        state.selectIds.add(id);
        state.selectAll = true;
      }

      if (state.selectIds.length == state.valid.length) {
        state.selectAll = true;
      }
      await getCartCompute();
    } catch (e) {
      //取消选中
      state.selectIds.remove(id);
      state.selectAll = false;
      showError(e, "取消选中失败");
    } finally {
      update();
    }
  }

  /// 全选
  Future<void> onAllSelectChanged(bool value) async {
    try {
      state.selectIds = [];
      if (value) {
        for (var item in state.valid) {
          state.selectIds.add(item['id']);
        }
      }
      state.selectAll = value;
      await getCartCompute();
    } catch (e) {
      state.selectIds = [];

      state.selectAll = false;
    } finally {
      update();
    }
  }

  /// 计算购物车价格
  Future<void> getCartCompute() async {
    if (state.selectIds.isEmpty) {
      state.sumPrice = "0.00";
      update();
      return;
    }
    var data = await CartApi.getCartCompute(ids: state.selectIds);
    state.sumPrice = data['deduction']?['sum_price']?.toString() ?? "0.00";
    update();
  }

  ///一键删除
  Future<void> _deleteCartIds(ids) async {
    await CartApi.delCart(ids: ids);
    await getCartList();
  }

  void clearInvalid() {
    _deleteCartIds(state.invalid.map((e) => e['id']).toList());
    update();
  }

  void onManageChanged() {
    state.isManage = !state.isManage;
    update();
  }

  Future<void> sumCartNum(item) async {
    var cartNum = item['cart_num'] + 1;
    await CartApi.setCartNum(id: item['id'], num: cartNum);
    await getCartList();
    await getCartCompute();
    update();
  }

  Future<void> subCartNum(item) async {
    var cartNum = item['cart_num'] - 1;
    await CartApi.setCartNum(id: item['id'], num: cartNum);
    await getCartList();
    await getCartCompute();

    update();
  }

  Future<void> onDeleteSelected() async {
    if (state.selectIds.isEmpty) {
      EasyLoading.showError("请选择要删除的商品");
      return;
    }
    try {
      EasyLoading.show(status: "删除中...");
      await _deleteCartIds(state.selectIds);
      state.selectIds = [];
      state.selectAll = false;
      state.isManage = false;
      await getCartList();
      await getCartCompute();
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "删除失败");
    }
  }

  /// 显示优惠券列表
  void onShowCoupons() {
    showAppBottomSheet(
      Get.context!,
      CouponsView(),
      initController: () async {
        await Get.find<CouponsController>().init();
      },
    );
  }

  //获取优惠卷列表

  void toOrderConfirm() {
    if (state.selectIds.isEmpty) {
      EasyLoading.showError("请选择要结算的商品");
      return;
    }
    Get.toNamed(
      AppRouters.mall_order_confirm,
      arguments: {'cartId': state.selectIds.join(','), 'new': 0},
    );
  }

  /// 重置购物车
  void resetCart(int id, int productId) async {
    var data = await showAppBottomSheet(
      Get.context!,
      SkuView(),
      initController: () {
        Get.find<SkuController>().initWith(productId, '0', isCart: true);
      },
    );
    try {
      EasyLoading.show(status: "添加购物车中...");
      if (data != null && (data as Map)['sku'] != null) {
        var sku = data['sku'];
        var productId = data['product_id'];
        var unique = sku['unique'];
        var num = data['num'] ?? 1;

        await CartApi.resetCart(
          id: id,
          productId: productId,
          num: num,
          unique: unique,
        );
      }
      await state.refreshController.requestRefresh();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "重置购物车失败");
    }
  }

  void toGoodsDetail(int id) {
    Get.toNamed(AppRouters.mall_goods_detail, arguments: {'id': id});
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

  bool isManage = false;

  bool selectAll = false;

  /// 合计价格
  var sumPrice = "0.00";
}
