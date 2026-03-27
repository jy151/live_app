import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/user.dart';
import 'package:live/api/store/order.dart';
import 'package:live/api/store/goods.dart';
import 'package:live/router/app_routers.dart';
import 'package:live/page/mall/chat/wss.dart';
import 'package:live/api/store/store_integral.dart';
import 'package:flutter/src/widgets/editable_text.dart';
import 'package:flutter/src/widgets/scroll_controller.dart';

class ChatController extends GetxController {
  TextEditingController? messageController = TextEditingController();
  List messageList = [];

  late MessageWss _messageWss;
  var uid = 0;

  ScrollController scrollController = ScrollController();

  var orderId = 0;
  var productId = 0;
  var isReturen = false;
  var type = 0;

  late FocusNode focusNode;

  var product = {};
  var order = {};
  var logger = Logger();
  var toUid = 0;

  /// 客服 ID
  @override
  void onInit() async {
     focusNode = FocusNode();
    if (Get.arguments != null) {
      orderId = Get.arguments['orderId'] ?? 0;
      productId = Get.arguments['productId'] ?? 0;
      isReturen = Get.arguments['isReturen'] ?? false;
      type = Get.arguments['type'] ?? 0; // 0.正常 2.积分
      toUid = Get.arguments['to_uid'] ?? 0;
    }

   

    focusNode.addListener(() {
      if (focusNode.hasFocus) {
        Future.delayed(Duration(milliseconds: 100), () {
          scrollController.animateTo(
            scrollController.position.maxScrollExtent,
            duration: Duration(milliseconds: 100),
            curve: Curves.easeInOut,
          );
        });
      }
    });

    _messageWss = MessageWss();
    _messageWss.connect(
      type: "user",
      form_type: 3,
      onOpen: () {
        print('WebSocket连接已打开');
      },
      onMessage: onMessage,
      onClose: () {
        print('WebSocket连接已关闭');
      },
      onError: (error) {
        print('WebSocket错误: $error');
      },
    );

    await getProductInfo();
    await getOrderInfo();
    await getMessageList();
    super.onInit();
  }

  /// 获取商品详情
  Future<void> getProductInfo() async {
    if (productId == 0) {
      return;
    }
    if (type == 2) {
      var data = await StoreIntegralApi.getGoodsDetail(productId);
      product = data['storeInfo'];
    } else {
      var data = await GoodsApi.getGoodsDetail(productId);
      product = data['storeInfo'];
      logger.i(product);
    }

    update();
  }

  Future<void> getOrderInfo() async {
    if (orderId == 0) {
      return;
    }
    var data = await OrderApi.getOrderDetail(orderId.toString());
    order = data;
    logger.i(order);
  }

  Future getMessageList() async {
    var data = await UserApi.getServiceRecord(limit: 15, toUid: toUid);
    messageList = data['serviceList'];
    uid = data['uid'];

    update();
    Future.delayed(Duration(milliseconds: 100), () {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void onClose() {
    _messageWss.disconnect();
    messageController?.dispose();
    super.onClose();
  }

  void onMessage(String message) {
    //判断是否是 json
    var messageJson;
    try {
      messageJson = jsonDecode(message);
    } catch (e) {
      return;
    }
    if (messageJson['type'] == 'reply' || messageJson['type'] == 'chat') {
      messageList.add(messageJson['data']);
      update();
      Future.delayed(Duration(milliseconds: 100), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  void sendMessage(String message, {type = 1}) {
    var messageJson = {
      "data": {"msn": message, "type": type, "to_uid": uid},
      "form_type": 3,
      "type": "chat",
    };
    _messageWss.sendJsonMessage(messageJson);
    messageController?.clear();
  }

  void snedProduct({required int type}) {
    var data = product['product_id'];
    sendMessage(data.toString(), type: 5);
  }

  void toProductDetail(id) {
    Get.toNamed(AppRouters.mall_goods_detail, arguments: {'id': id});
  }

  void toOrderDetail(item) {
    var status = item['_status'];
    var type = status['_type'];

    //带核销
    if (type == 5) {
      Get.toNamed(AppRouters.mall_order_verify, arguments: {'id': item['id']});
    }
    //待发货
    if (type == 1 ||
        type == 2 ||
        type == 3 ||
        type == -2 ||
        type == 4 ||
        type == 0) {
      Get.toNamed(AppRouters.mall_order_detail, arguments: {'id': item['id']});
    }
  }

  void snedOrder() {
    var num = 0;
    if (isReturen) {
      num = 7;
    } else {
      num = 6;
    }
    sendMessage(order['order_id'], type: num);
  }
}
