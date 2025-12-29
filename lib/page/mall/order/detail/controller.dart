import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class OrderDetailController extends GetxController {
  OrderDetailState state = OrderDetailState();
  final Logger _logger = Logger();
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

  void toEvaluate(item) {
    _logger.d("toEvaluate: ${item['unique']}");
    Get.toNamed(AppRouters.mall_order_evaluate, arguments: item['unique']);
  }

  void toOrderExpress() {
    Get.toNamed(
      AppRouters.mall_order_express,
      arguments: state.orderInfo['order_id'],
    );
  }
}

class OrderDetailState {
  var orderId = 0;
  var orderInfo = {};
}
