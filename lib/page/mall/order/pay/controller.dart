import 'dart:async';
import 'package:get/get.dart';
import 'package:fluwx/fluwx.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/app_service.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class PayController extends GetxController {
  var state = PayState();
  var timer;

  var payTimer;

  UserService userService = Get.find<UserService>();
  AppService appService = Get.find<AppService>();
  @override
  void onInit() async {
    state.order_id = Get.arguments['orderId'];
    state.id = Get.arguments['id'];
    await cashierOrder();
    super.onInit();
  }

  Future<void> cashierOrder() async {
    try {
      EasyLoading.show(status: '获取订单信息...');
      var data = await OrderApi.cashierOrder(state.order_id);
      state.invalid_time = data['invalid_time'];
      state.pay_price = data['pay_price'];
      _startCountdown();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, '创建订单失败');
    }
  }

  /// 开始倒计时
  void _startCountdown() {
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final remaining = state.invalid_time - now;

      if (remaining <= 0) {
        // 时间到达，结束倒计时
        state.time = ['00', '00', '00'];
        timer.cancel();
        update();
        return;
      }

      // 计算时分秒
      final hours = remaining ~/ 3600;
      final minutes = (remaining % 3600) ~/ 60;
      final seconds = remaining % 60;

      // 格式化为两位数字符串
      state.time = [
        hours.toString().padLeft(2, '0'),
        minutes.toString().padLeft(2, '0'),
        seconds.toString().padLeft(2, '0'),
      ];

      update();
    });
  }

  void setPayFun(String payFun) {
    state.payFun = payFun;
    update();
  }

  @override
  void onClose() {
    payTimer?.cancel();
    timer?.cancel();
    super.onClose();
  }

  void pay() async {
    if (state.payFun == 'yue') {
      try {
        EasyLoading.show(status: '余额支付中...');
        var data = await OrderApi.payOrder({
          "uni": state.order_id,
          "paytype": state.payFun,
          "from": "weixinh5",
          "quitUrl": "",
        });
        EasyLoading.dismiss();
        userService.syncUserInfo();
        Get.back();
        await Get.toNamed("${AppRouters.mall_order_pay}/status");
      } catch (e) {
        showError(e, '余额支付失败');
      }
    } else if (state.payFun == 'wexin') {
      var data = await OrderApi.payOrder({
        "uni": state.order_id,
        "paytype": "weixin",
        "from": "weixin",
        "quitUrl": "",
      });
      var jsConfig = data['result']['jsConfig'];
      var isPay = await appService.fluwx.pay(
        which: Payment(
          appId: jsConfig['appid'],
          partnerId: jsConfig['partnerid'],
          prepayId: jsConfig['prepayid'],
          packageValue: jsConfig['package'],
          nonceStr: jsConfig['noncestr'],
          timestamp: jsConfig['timestamp'].toInt(),
          sign: jsConfig['sign'],
        ),
      );
      if (isPay) {
        payTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
          var data = await OrderApi.getOrderDetail(state.id);
          if (data['paid'] == 1) {
            userService.syncUserInfo();
            Get.back();
            await Get.toNamed("${AppRouters.mall_order_pay}/status");
          }
        });
      }
    } else if (state.payFun == 'alipay') {
      EasyLoading.showInfo("暂未开发支付宝支付");
    }
  }
}

class PayState {
  var id = '';
  var order_id = '';
  var invalid_time = 1766580010; //到期时间
  var pay_price = '0.00'; //支付金额
  var time = ['00', '00', '00']; //倒计时

  //支付方式
  var payFun = 'yue'; //yue 余额支付 alipay支付宝  weixin微信支付
}
