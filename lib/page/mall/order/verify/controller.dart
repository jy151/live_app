import 'package:get/get.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class OrderVerifyController extends GetxController {
  final state = OrderVerifyState();
  @override
  void onInit() async {
    var arguments = Get.arguments;
    if (arguments == null || arguments['id'] == null) {
      EasyLoading.showError("获取订单信息失败");
      Get.back();
      return;
    }
    state.isPoints = arguments['isPoints'] ?? false;
    state.orderId = arguments['id'];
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

  bool showRefundButton(item) {
    var orderInfo = state.orderInfo;

    return orderInfo['is_apply_refund'] == true &&
        (orderInfo['refund_status'] == 0) &&
        (item['refund_num'] != item['cart_num']) &&
        (num.tryParse(orderInfo['paid'].toString()) != null &&
            num.parse(orderInfo['paid'].toString()) > 0) &&
        (item['is_support_refund'] == 1) &&
        (orderInfo['type'] != 8 && orderInfo['type'] != 10);
  }

  /// 判断该订单商品是否能立即评价
  bool canEvaluate(item) {
    final status = state.orderInfo['_status'];
    final pid = item['pid'];
    final isReply = item['is_reply'];
    final evaluate = status != null && status['_type'] == 3 ? 3 : 0;
    return evaluate == 3 && isReply == 0 && pid != -1;
  }

  void toEvaluate(item) async {
    await Get.toNamed(
      AppRouters.mall_order_evaluate,
      arguments: item['unique'],
    );
    await getOrderInfo();
  }

  void toRefundOneGoods(item) async {
    Get.toNamed(
      "${AppRouters.mall_order_detail}/reason",
      arguments: {
        'order_id': state.orderInfo['order_id'],
        'id': state.orderInfo['id'],
        'cart_ids': [
          {'cart_id': item['id'], 'cart_num': item['cart_num']},
        ],
      },
    );
    await getOrderInfo();
  }

  void toChat() {
    Get.toNamed(AppRouters.mall_chat, arguments: {
      'orderId':   state.orderId ,
    }); 
  }

  void callPhone() {
   launchUrl(Uri.parse('tel:${state.orderInfo['system_store']['phone']}'));
  }

  void toAmap() {
     var orderInfo = state.orderInfo;
     openAmap(double.parse(orderInfo['system_store']['latitude']), double.parse(orderInfo['system_store']['longitude']));
  } 
}

class OrderVerifyState {
  var orderId = 0;
  var orderInfo = {};
  var isPoints = false;
}
