import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/cart.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/store.dart';
import 'package:live/api/store/order.dart';
import 'package:geolocator/geolocator.dart';
import 'package:live/api/store/coupons.dart';
import 'package:live/api/store/address.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:live/page/user/address/select/view.dart';
import 'package:live/page/user/coupon/order_coupon/view.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:live/page/user/address/select/controller.dart';
import 'package:live/page/user/coupon/order_coupon/controller.dart';

class OrderConfirmController extends GetxController {
  var state = OrderConfirmState();
  var userService = Get.find<UserService>();
  final _logger = Logger();

  @override
  void onInit() async {
    var arguments = Get.arguments;
    state.cartId = arguments['cartId'];
    state.newType = arguments['new'] ?? 1;
    state.isPoints = arguments['isPoints'] ?? false;
    if (state.cartId == null) {
      Get.back();
      return;
    }
    await checkShipping();

    super.onInit();
  }

  Future<void> checkShipping() async {
    try {
      EasyLoading.show(status: '正在加载订单信息...');
      var data = await OrderApi.checkShipping(state.cartId!, state.newType);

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
        //获取定位信息
        try { 
            await getStore();
        } catch (e) {
          EasyLoading.showError("获取定位失败");
        }
      
      }

      // 商城配送、门店配送
      if (isDisplay.contains('1') ||
          isDisplay.contains(1) ||
          isDisplay.contains('3') ||
          isDisplay.contains(3)) {
        await getAddressDefault();
      }

      await computedOrder();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, '获取订单信息失败');
  
    }
  }

  ///加载门店信息
  Future<void> getStore() async {
    state.storeId = userService.user.value.belongStoreId ?? 0;
    state.contacts = userService.user.value.realName ?? '';
    state.contactsTel = userService.user.value.phone ?? '';
    var position;
    try {
      position = await getCurrentLocation();
      _logger.d("######定位信息${position.latitude},${position.longitude}");
   
    } catch (e) {
      // EasyLoading.showError("获取定位失败");
      position = null;
    }
       //获取门店信息
      var data = await StoreApi.getStoreDetail(
        storeId: state.storeId, 
        latitude: position == null ? 0 : position.latitude,
        longitude: position == null ? 0 : position.longitude,
      );
      _logger.i(data);
      state.storeInfo = data['info'];
      update();
  }

  Future<Position?> getCurrentLocation() async {
    state.isPermissionIng = true;
    update();
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar('定位未开启', '请先打开系统定位服务');
        await Geolocator.openLocationSettings();
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        Get.snackbar('定位权限被拒绝', '请允许定位权限后再试');
        return null;
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar('定位权限被永久拒绝', '请到系统设置中手动开启定位权限');
        await Geolocator.openAppSettings();
        return null; 
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
    
      );
    } catch (e) {
      throw e;
     
    } finally {
      state.isPermissionIng = false;
      update();
    }
  }

  /// 获取订单优惠券
  Future<void> showCoupons() async {
    final data = await showAppBottomSheet<dynamic>(
      Get.context!,
      OrderCouponView(),
      initController: () async {
        await Get.find<OrderCouponController>().init(state.couponId, () {
          return state.couponList;
        });
      },
    );
    if (data != null) {
      state.couponTitle = data['coupon_title'];
      var couponId = data['id'].toString();
      state.couponId = couponId == state.couponId ? '0' : couponId;
      await computedOrder();
    }

    update();
  }

  ///加载优惠券列表
  Future<void> getOrderCoupons() async {
    state.couponList =
        await CouponsApi.getOrderCoupons(state.totalPrice.toString(), {
          "cartId": state.cartId!,
          "new": state.newType,
          "shipping_type": state.shippingType + 1,
          'store_id': state.storeId,
        });
    var isHas = state.couponList.any(
      (element) => element['id'].toString() == state.couponId,
    );
    if (isHas) {
      return;
    } else {
      state.couponId = '0';
    }
  }

  ///计算订单
  Future<void> computedOrder() async {
    await orderConfirm();
    //获取优惠券列表

    var data = await OrderApi.computedOrder(state.orderKey, {
      "shipping_type": state.shippingType + 1,
      'payType': "weixin",
      'useIntegral': state.useIntegral ? 1 : 0,
      'addressId': state.addressId,
      // 'addressId': 7,
      'couponId': state.couponId,
    });

    // 设置总价
    state.totalPrice = (data['result']['pay_price'] ?? 0).toString();
    // 设置总积分
    state.totalIntegral = (data['result']['pay_integral'] ?? 0).toString();
    // 设置积分抵扣价格
    state.integral_price = (data['result']['deduction_price'] ?? 0).toString();
    // 设置优惠券价格
    state.coupon_price = (data['result']['coupon_price'] ?? 0).toString();
    state.pay_integral = (data['result']['pay_integral'] ?? 0).toString();
    // 设置促销详情
    state.promotions_detail = data['result']['promotions_detail'];
    // 设置积分：如果使用积分则用剩余积分，否则用用户积分
    final userService = Get.find<UserService>();
    state.integral = state.useIntegral
        ? (data['result']['SurplusIntegral'] ??
              userService.user.value.integral ??
              0)
        : (userService.user.value.integral ?? 0);

    // 更新 priceGroup 的邮费：shippingType == 0 (快递配送) 时邮费为 0，否则为 pay_postage
    state.priceGroup['storePostage'] = state.shippingType == 0
        ? 0
        : data['result']['pay_postage'] ?? 0;
    state.priceGroup['storePostageDiscount'] =
        data['result']['storePostageDiscount'] ?? 0;
    if (!state.isPoints) {
      await getOrderCoupons();
    }

    update();
  }

  Future<void> orderConfirm() async {
    try {
      var data = await OrderApi.orderConfirm(
        cartId: state.cartId!,
        newType: state.newType,
        addressId: state.addressId,
        shippingType: state.shippingType + 1,
        storeId: state.storeId,
        couponId: state.couponId,
        luckRecordId: '',
      );
      state.cartList = data['cartInfo'] ?? [];
      state.orderKey = data['orderKey'] ?? '';
      state.priceGroup = data['priceGroup'] ?? {};
      update();
    } catch (e) {
      showError(e, '确认订单失败');
    }
  }

  void subNum(var item) async {
    var cartNum = item['cart_num'] - 1;
    await CartApi.addCart(
      key: item['id'],
      productId: item['product_id'],
      cartNum: cartNum,
      deliveryType: null,
      newAdd: state.newType,
      uniqueId: item['product_attr_unique'],
      is_set: 1,
    );
    await computedOrder();
  }

  void addNum(var item) async {
    var cartNum = item['cart_num'] + 1;
    await CartApi.addCart(
      key: item['id'],
      productId: item['product_id'],
      cartNum: cartNum,
      deliveryType: null,
      newAdd: state.newType,
      uniqueId: item['product_attr_unique'],
      is_set: 1,
    );
    await computedOrder();
  }

  void showSelectAddress() async {
    if (state.isDisplay.contains('2')) {
      return;
    }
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
      await computedOrder();
      update();
    }
  }

  /// 获取默认地址去
  Future<void> getAddressDefault() async {
    var data = await AddressApi.getAddressDefault();
    if (data.isNotEmpty) {
      state.address = data ?? {};
      state.addressId = data['id'];
      await computedOrder();
    }
    update();
  }

  void createOrder() async {
    try {
      var data = await OrderApi.createOrder(state.orderKey, {
        "collate_code_id": 0,
        "custom_form": [[]],
        "real_name": state.isDisplay.contains('2')
            ? state.contacts
            : state.address['real_name'],
        "phone": state.isDisplay.contains('2')
            ? state.contactsTel
            : state.address['phone'],
        "addressId": state.address['id'],
        "formId": "",
        "couponId": state.couponId,
        "payType": "weixin",
        "useIntegral": state.useIntegral,
        "bargainId": 0,
        "combinationId": 0,
        "discountId": 0,
        "pinkId": 0,
        "seckill_id": 0,
        "mark": state.remark,
        "store_id": state.storeId,
        "from": "weixinh5",
        "shipping_type": state.shippingType + 1,
        "new": state.newType,
        "invoice_id": "",
        "quitUrl": "",
      });
      Get.back();
      Get.toNamed(
        AppRouters.mall_order_pay,
        arguments: {
          "id": data['result']['id'],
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
  //门店 id
  int storeId = 0;
  int addressId = 0;
  String deliveryType = '1'; // 配送方式
  int shippingType = 1; // 购物方式
  //可用配送方式
  var isDisplay = []; 
  var couponId = '0';
  var couponList = [];
  var couponTitle = '';
  var cartList = [];
  var address = {};
  var priceGroup = {};
  var orderKey = "";
  var useIntegral = false;
  var newType = 1;
  //留言
  var remark = "";
 
  // 订单价格相关
  var totalPrice = "0"; // 总价
  var totalIntegral = "0"; // 总积分
  var integral_price = "0"; // 积分抵扣价格
  var coupon_price = "0"; // 优惠券价格
  var pay_integral = "0"; // 支付积分
  var promotions_detail = []; // 促销详情
  var integral = 0; // 积分

  var storeInfo = {};
  Position? position;

  var contacts = ''; //联系人
  var contactsTel = ''; //联系人电话
  /// 是否是积分视频
  var isPoints = false;

  /// 权限验证中
  var isPermissionIng = false;
}
