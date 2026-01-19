import 'dart:async';
import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class PayController extends GetxController {
  var state = PayState();
  var timer;

  UserService userService = Get.find<UserService>();

  @override
  void onInit() async {
    state.order_id = Get.arguments['orderId'];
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
      EasyLoading.showInfo("暂未开发微信支付");
    } else if (state.payFun == 'alipay') {
      EasyLoading.showInfo("暂未开发支付宝支付");
    }
  }
}

class PayState {
  var order_id = '';
  var invalid_time = 1766580010; //到期时间
  var pay_price = '0.00'; //支付金额
  var time = ['00', '00', '00']; //倒计时

  //支付方式
  var payFun = 'yue'; //yue 余额支付 alipay支付宝  weixin微信支付
}
