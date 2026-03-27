import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/wigets/view.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/admin.dart';
import 'package:live/api/store/order.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class OrderDetailController extends GetxController {
  OrderDetailState state = OrderDetailState();
  final Logger _logger = Logger();
  var isAdmin = false;
  @override
  void onInit() async {
    var arguments = Get.arguments;
    if (arguments == null || arguments['id'] == null) {
      EasyLoading.showError("获取订单信息失败");
      Get.back();
      return;
    }
    state.orderId = arguments['id'].toString();
    isAdmin = arguments['isAdmin'] ?? false;
    await getOrderInfo();
    super.onInit();
  }

  Future<void> getOrderInfo() async {
    try {
      EasyLoading.show(status: "加载中...");
      if (isAdmin) {
        var data = await AdminApi.getOrderDetail(state.orderId);
        state.orderInfo = data;
      } else {
        var data = await OrderApi.getOrderDetail(state.orderId);
        state.orderInfo = data;
        state.shipping_type = data['shipping_type'];
        buttonVisible();

      }
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "获取订单信息失败");
    }
  }

  void toEvaluate(item) async {
    _logger.d("toEvaluate: ${item['unique']}");
    await Get.toNamed(
      AppRouters.mall_order_evaluate,
      arguments: item['unique'],
    );
    await getOrderInfo();
  }

  void toOrderExpress() {
    Get.toNamed(
      AppRouters.mall_order_express,
      arguments: state.orderInfo['order_id'],
    );
  }

  void buttonVisible() {
    var orderInfo = state.orderInfo;
    var _status = orderInfo['_status'] ?? {};
    int type = int.tryParse(_status['_type']?.toString() ?? '0') ?? 0;
    var delivery_type = orderInfo['delivery_type'];
    int seckill_id = orderInfo['seckill_id'] != null
        ? int.tryParse(orderInfo['seckill_id'].toString()) ?? 0
        : 0;
    int bargain_id = orderInfo['bargain_id'] != null
        ? int.tryParse(orderInfo['bargain_id'].toString()) ?? 0
        : 0;
    int discount_id = orderInfo['discount_id'] != null
        ? int.tryParse(orderInfo['discount_id'].toString()) ?? 0
        : 0;
    int combination_id = orderInfo['combination_id'] != null
        ? int.tryParse(orderInfo['combination_id'].toString()) ?? 0
        : 0;
    var status = {
      'type': type == 9 ? -9 : type,
      'class_status': 0,
      'class_again': 0,
    };

    if (type == 1 && combination_id > 0) {
      status['class_status'] = 1; // 查看拼团
    }

    if (type == 2 && delivery_type == 'express') {
      status['class_status'] = 2; // 查看物流
    }

    if (type == 2) {
      status['class_status'] = 3; // 确认收货
    }

    if (type == 4 || type == 0) {
      status['class_status'] = 4; // 删除订单
    }

    if (seckill_id == 0 &&
        bargain_id == 0 &&
        combination_id == 0 &&
        discount_id == 0 &&
        (orderInfo['type'] == null || orderInfo['type'] == 0) &&
        (type == 3 || type == 4)) {
      status['class_status'] = 5; // 再次购买（待评价、已完成）
    }

    if (seckill_id == 0 &&
        bargain_id == 0 &&
        combination_id == 0 &&
        discount_id == 0 &&
        (orderInfo['type'] == null || orderInfo['type'] == 0) &&
        (type == 1 || type == 2 || type == 5)) {
      status['class_again'] = 6; // 再次购买 （待发货、待收货、部分核销）
    }

    state.status = status;
    state.split = orderInfo['split'] ?? [];
    state.evaluate = orderInfo['_status']['_type'] == 3 ? 3 : 0;
    update();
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

  void toRefund(item) async {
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
  }

  void toBathRefund() {
    Get.toNamed(
      AppRouters.mall_order_refund,
      arguments: {'id': state.orderId, 'order_id': state.orderInfo['order_id']},
    );
  }

  void toPay() {
    Get.toNamed(
      AppRouters.mall_order_pay,
      arguments: {'orderId': state.orderInfo['order_id']},
    );
  }

  void orderTake() async {
    try {
      showConfirmDialog(
        context: Get.context!,
        title: "确认收货",
        content: "确认收货后，订单状态将变为已收货",
        onConfirm: () async {
          await OrderApi.orderTake(state.orderInfo['order_id']);
          await getOrderInfo();
          Get.back();
        },
      );
    } catch (e) {
      showError(e, "确认收货失败");
    }
  }

  void toChat() {
    Get.toNamed(AppRouters.mall_chat, arguments: {
      'orderId':state.orderId,
    });
  }
}

class OrderDetailState {
  var orderId = '';
  var orderInfo = {};
  var status = {};
  var split = [];
  var evaluate = 0;

  var shipping_type = 0;

  bool get showExpressButton {
    return split.isEmpty &&
        orderInfo['delivery_type'] == 'express' &&
        [2, 3, 4].contains(status['type']) &&
        [3, 5].contains(status['class_status']);
  }
}
