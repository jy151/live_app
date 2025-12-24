import 'dart:async';
import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class PayController extends GetxController {
  var state = PayState();
  var timer;

  @override
  void onInit() async {
    state.orderKey = Get.arguments['orderKey'];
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

  @override
  void onClose() {
    timer?.cancel();
    super.onClose();
  }
}

class PayState {
  var orderKey = '';
  var order_id = '';
  var invalid_time = 1766580010; //到期时间
  var pay_price = '0.00'; //支付金额
  var time = ['00', '00', '00']; //倒计时
}
