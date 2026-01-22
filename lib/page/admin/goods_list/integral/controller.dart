import 'dart:convert';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/store/admin.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';


class AdminGoodsIntegralController extends GetxController {
  var state = AdminGoodsIntegralState();
  var logger = Logger();

  @override
  void onInit() async {
    await getIntegralAttr(Get.arguments['id']);
    super.onInit();
  }

  Future<void> getIntegralAttr(int id) async {
    state.list = await AdminApi.getIntegralAttr(id: id);
    update();
  }

  void onSave(var list) async {
    try{
      EasyLoading.show(status: '加载中...');
    
      await AdminApi.setIntegralAttr(Get.arguments['product_id'], list ,'integral',Get.arguments['id']);
  
      EasyLoading.dismiss();
      Get.back();
    } catch (e) {
      EasyLoading.showError('操作失败');
    }
  }
}

class AdminGoodsIntegralState {
  var goodsInfo = {};
  var list = [];
}
