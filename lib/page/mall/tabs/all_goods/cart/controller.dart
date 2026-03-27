import 'package:get/get.dart';
import 'package:live/api/store/cart.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/auth_service.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AllGoodsCartController extends GetxController {
  final state = AllGoodsCartState();
  final UserService userService = Get.find<UserService>();
  final AuthService authService = Get.find<AuthService>();
  void init() async {
    if (!authService.isLogin.value) {
      Get.back();
      return;
    }

    state.valid = [];
    await getValid();
    await getCartCount();
  }

  Future<void> getValid() async {
    state.valid.clear();
    var validdata = await CartApi.getCartList(
      1,
      9999,
      storeId: userService.user.value.belongStoreId,
    );
    //购物车
    /// 有效列表

    var valid = validdata['valid'] ?? [];
    for (var item in valid) {
      var cart = item['cart'];
      state.valid.addAll(cart);
    }
    update();
  }

  ///一键删除
  void deleteCartIds() async {
    try {
      if (state.valid.isEmpty) {
        EasyLoading.showError("购物车为空");
        return;
      }
      EasyLoading.show(status: "清空中...");
      await CartApi.delCart(ids: state.valid.map((e) => e['id']).toList());
      await getValid();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "清空购物车失败");
    }
  }

  Future<void> sumCartNum(item) async {
    try {
      EasyLoading.show(status: "增加购物车数量中...");
      var cartNum = item['cart_num'] + 1;
      await CartApi.setCartNum(id: item['id'], num: cartNum);

      await getCartCount();

      item['cart_num'] = cartNum;
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "增加购物车数量失败");
    }
  }

  Future<void> subCartNum(item) async {
    try {
      EasyLoading.show(status: "减少购物车数量中...");
      var cartNum = item['cart_num'] - 1;
      await CartApi.setCartNum(id: item['id'], num: cartNum);
      await getCartCount();
      item['cart_num'] = cartNum;
      EasyLoading.dismiss();
      update();
    } catch (e) {
      showError(e, "减少购物车数量失败");
    }
  }

  /// 获取购物车数量
  Future<void> getCartCount() async {
    var data = await CartApi.getCartCount(
      storeId: userService.user.value.belongStoreId,
    );
    state.cartCount = data['count'] ?? 0;
    state.sumPrice = data['sum_price'].toString();
    state.cartListIds = data['ids'] ?? [];
    update();
  }


    void toPayment() async {
    try {
      EasyLoading.show(status: "去结算中...");

      /// 获取有效商品
      var validdata = await CartApi.getCartList(
        1,
        9999,
        storeId: userService.user.value.belongStoreId,
      );
      var valid = validdata['valid'] ?? [];
      var cartList = [];
      for (var item in valid) {
        var cart = item['cart'];
        cartList.addAll(cart);
      }
      if (cartList.isEmpty) {
        EasyLoading.showError("请选择商品");
        return;
      }
      EasyLoading.dismiss();

      Get.toNamed(
        AppRouters.mall_order_confirm,
        arguments: {'cartId': cartList.map((e) => e['id']).join(','), 'new': 0},
      );
    } catch (e) {
      showError(e, "去结算失败");
    }
  }
}

class AllGoodsCartState {
  List valid = [];
  int cartCount = 0;
  String sumPrice = '0.00';
  List cartListIds = [];
}
