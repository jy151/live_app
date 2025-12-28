import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class OrderVerifyController extends GetxController {
  final state = OrderVerifyState();
  @override
  void onInit() async {
    var arguments = Get.arguments;
    if (arguments == null) {
      EasyLoading.showError("获取订单信息失败");
      Get.back();
      return;
    }
    state.orderId = arguments;
    await getOrderInfo();
    super.onInit();
  }

  Future<void> getOrderInfo() async {
    try {
      EasyLoading.show(status: "加载中...");
      var data = await OrderApi.getOrderDetail(state.orderId);
      state.orderInfo = data;
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "获取订单信息失败");
    }
  }

  void toRefund() {
    Get.toNamed(
      AppRouters.mall_order_refund,
      arguments: {'id': state.orderId, 'order_id': state.orderInfo['order_id']},
    );
  }
}

class OrderVerifyState {
  var orderId = 0;
  var orderInfo = {};
}
