import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class OrderExpressController extends GetxController {
  OrderExpressState state = OrderExpressState();

  @override
  void onInit() async {
    var arguments = Get.arguments;
    if (arguments == null) {
      Get.back();
      return;
    }
    state.orderId = arguments;
    await getOrderExpress();
    super.onInit();
  }

  Future<void> getOrderExpress() async {
    try {
      EasyLoading.show(status: '加载中...');
      var data = await OrderApi.getOrderExpress(state.orderId);
      state.timeLine = data['express'];
      state.orderInfo = data['order'];
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "获取物流信息失败");
    }
  }
}

class OrderExpressState {
  String orderId = "";
  List timeLine = [];

  var orderInfo = {};
}
