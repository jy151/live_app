import 'dart:async';
import 'package:get/get.dart';
import 'package:fluwx/fluwx.dart';
import 'package:live/api/store/recharge.dart';
import 'package:live/service/app_service.dart';
import 'package:live/service/user_service.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class RechargeMethodController extends GetxController {
  final state = RechargeMethodState();
  final appService = Get.find<AppService>();
  final userService = Get.find<UserService>();

  Timer? _countdownTimer;
  Timer? _payTimer;
  @override
  void onInit() async {
    var arguments = Get.arguments;
    state.rechar_id = arguments['rechar_id'];
    state.price = arguments['price'].toString();
    state.method = arguments['method'];
    await getInfo();

    _startCountdown();
    update();
    super.onInit();
  }

  Future<void> getInfo() async {
    /// 下单
    var res = await RechargeApi.recharge(
      rechar_id: state.rechar_id,
      price: state.price,
      from: 'routine',
    );
    state.order_id = res['order_id'];
  }

  void _startCountdown() {
    _stopCountdown();
    state.remainSeconds = 60 * 60; // 60 分钟
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.remainSeconds <= 0) {
        _stopCountdown();
      } else {
        state.remainSeconds--;
      }
      update();
    });
  }

  void _stopCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  void pay() async {
    if (state.order_id.isEmpty) {
      EasyLoading.showError("订单号获取失败");
      return;
    }

    var res = await RechargeApi.pay(uni: state.order_id);
    var jsConfig = res['result']['jsConfig'];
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

    _payTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
       var resp = await RechargeApi.isOrder(state.order_id);
       if (resp['paid'] == 1) {
        //  已支付 
        EasyLoading.showSuccess("支付成功");
        await userService.syncUserInfo();
        Get.back();
        timer.cancel();
       }else{
        // 未支付
       }
    });
    
  }

  @override
  void onClose() { 
    _payTimer?.cancel();
    _stopCountdown();
    super.onClose();
  }
}

class RechargeMethodState {
  var rechar_id = 0;
  var price = "";
  var method = "";
  var order_id = "";

  /// 倒计时剩余秒数（60分钟 = 3600秒）
  int remainSeconds = 3600;

  /// 格式化为 hh:mm:ss
  String get hours => (remainSeconds ~/ 3600).toString().padLeft(2, '0');
  String get minutes =>
      ((remainSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
  String get seconds => (remainSeconds % 60).toString().padLeft(2, '0');
}
