import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AfterSalesDetailController extends GetxController {
  var state = AfterSalesDetailState();

  @override
  void onInit() async {
    var arguments = Get.arguments;
    state.orderId = arguments['order_id'];
    await getRefundDetail();
    super.onInit();
  }

  Future<void> getRefundDetail() async {
    var data = await OrderApi.getRefundDetail(state.orderId);
    state.orderInfo = data;
    update();
  }

  Future<void> cancelRefund() async {
    try {
      EasyLoading.show(status: "撤销退款中...");
      await OrderApi.cancelRefund(state.orderId);
      EasyLoading.showSuccess("撤销退款成功");
      Get.back();
      Get.back();
    } catch (e) {
      showError(e, "撤销失败");
    }
    update();
  }
}

class AfterSalesDetailState {
  var orderId = '';
  var orderInfo = {};
}
