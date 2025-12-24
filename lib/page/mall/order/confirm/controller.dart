import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/cart.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/api/store/address.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/page/user/address/select/view.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/user/address/select/controller.dart';

class OrderConfirmController extends GetxController {
  var state = OrderConfirmState();
  var _logger = Logger();

  @override
  void onInit() async {
    state.cartId = Get.arguments;
    if (state.cartId == null) {
      Get.back();
      return;
    }
    await checkShipping();
    await getAddressDefault();

    super.onInit();
  }

  Future<void> checkShipping() async {
    try {
      EasyLoading.show(status: '验证订单...');
      var data = await OrderApi.checkShipping(state.cartId!, '1');

      // 1：快递配送，2：到店核销，3：门店配送
      // 将 type 排序（正序）
      List<dynamic> types = List.from(data['type'] ?? []);
      types.sort(
        (a, b) => (a is int && b is int)
            ? a.compareTo(b)
            : a.toString().compareTo(b.toString()),
      );
      state.type = types;

      // isDisplay 类似于原 type
      List<dynamic> isDisplay = state.type;

      // isDisplay 到 state
      state.isDisplay = isDisplay;

      // 判断 deliveryType 是否在 isDisplay 里，如果没有，就取第一个或者'1'
      if (!state.isDisplay.contains(state.deliveryType)) {
        state.deliveryType = state.isDisplay.isNotEmpty
            ? state.isDisplay[0].toString()
            : '1';
      }

      // shippingType: deliveryType == '2' ? 1 : 0
      state.shippingType = state.deliveryType == '2' ? 1 : 0;

      // 商城配送：store_id = 0
      if (state.deliveryType == '1') {
        state.storeId = 0;
      }

      // 到店核销：addressId = 0
      if (state.deliveryType == '2') {
        state.addressId = 0;
      }

      // 到店核销、门店配送
      if (isDisplay.contains('2') ||
          isDisplay.contains(2) ||
          isDisplay.contains('3') ||
          isDisplay.contains(3)) {
        getList();
      }

      // 商城配送、门店配送
      if (isDisplay.contains('1') ||
          isDisplay.contains(1) ||
          isDisplay.contains('3') ||
          isDisplay.contains(3)) {
        getAddressInfo();
      }

      await orderConfirm();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, '获取订单信息失败');
    }
  }

  Future<void> getList() async {
    try {} catch (e) {
      showError(e, '获取订单列表失败');
    }
  }

  Future<void> getAddressInfo() async {
    try {} catch (e) {
      showError(e, '获取地址信息失败');
    }
  }

  Future<void> orderConfirm() async {
    try {
      var data = await OrderApi.orderConfirm(
        cartId: state.cartId!,
        newType: 1,
        addressId: state.addressId,
        shippingType: state.shippingType,
        storeId: state.storeId,
        couponId: '0',
        luckRecordId: '',
      );
      state.cartList = data['cartInfo'] ?? [];
      state.orderKey = data['orderKey'] ?? '';
      update();
    } catch (e) {
      showError(e, '确认订单失败');
    }
  }

  void subNum(var item) async {
    var cart_num = item['cart_num'] - 1;
    await CartApi.addCart(
      key: item['id'],
      productId: item['product_id'],
      cartNum: cart_num,
      deliveryType: null,
      newAdd: 1,
      uniqueId: item['product_attr_unique'],
      is_set: 1,
    );
    await orderConfirm();
  }

  void addNum(var item) async {
    var cart_num = item['cart_num'] + 1;
    await CartApi.addCart(
      key: item['id'],
      productId: item['product_id'],
      cartNum: cart_num,
      deliveryType: null,
      newAdd: 1,
      uniqueId: item['product_attr_unique'],
      is_set: 1,
    );
    await orderConfirm();
  }

  void showSelectAddress() async {
    var data = await showAppBottomSheet<dynamic>(
      Get.context!,
      AddressSelectView(),
      initController: () {
        Get.find<AddressSelectController>().init(state.addressId);
      },
    );
    if (data != null) {
      state.addressId = data['id'];
      state.address = data;
      await orderConfirm();
      update();
    }
  }

  /// 获取默认地址去
  Future<void> getAddressDefault() async {
    var data = await AddressApi.getAddressDefault();
    if (data.isNotEmpty) {
      state.address = data ?? {};
      state.addressId = data['id'];
      await orderConfirm();
    }
    update();
  }

  void createOrder() async {
    try {
      var data = await OrderApi.createOrder(state.orderKey, {
        "collate_code_id": 0,
        "custom_form": [[]],
        "real_name": state.address['real_name'],
        "phone": state.address['phone'],
        "addressId": state.address['id'],
        "formId": "",
        "couponId": state.couponId,
        "payType": "weixin",
        "useIntegral": false,
        "bargainId": 0,
        "combinationId": 0,
        "discountId": 0,
        "pinkId": 0,
        "seckill_id": 0,
        "mark": "",
        "store_id": state.storeId,
        "from": "weixinh5",
        "shipping_type": state.shippingType,
        "new": 1,
        "invoice_id": "",
        "quitUrl": "",
      });

      Get.toNamed(
        AppRouters.mall_order_pay,
        arguments: {
          "orderKey": data['result']['key'],
          "orderId": data['result']['order_id'],
        },
      );
    } catch (e) {
      showError(e, '创建订单失败');
    }
  }
}

class OrderConfirmState {
  String? cartId;
  var type = [];
  int storeId = 0;
  int addressId = 0;
  String deliveryType = '1'; // 配送方式
  int shippingType = 1; // 购物方式
  var isDisplay = []; //
  var couponId = '0';
  var cartList = [];
  var address = {};
  var orderKey = "";
}
