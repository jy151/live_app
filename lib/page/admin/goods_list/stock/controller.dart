import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:live/api/store/admin.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AdminGoodsStockController extends GetxController {
  var state = AdminGoodsStockState();
  
 late List<TextEditingController> stockControllers;
 late List<RxInt> stockType;
  @override
  void onInit() async {
    await getIntegralAttr(Get.arguments['id']);
    update();
    super.onInit();
  }

  Future<void> getIntegralAttr(int id) async {
     state.list = await AdminApi.getIntegralAttr(id: id);
         stockControllers = List.generate(
      state.list.length,
      (index) => TextEditingController(),
    );
    stockType = List.generate(
      state.list.length,
      (index) => 0.obs,
    ); // 0:入库, 1:出库
     update();
  
  }

   void onSave(var list) async {
    try{
      EasyLoading.show(status: '加载中...'); 
      
      await AdminApi.setIntegralAttr(Get.arguments['product_id'], list ,'stock',null);
      EasyLoading.dismiss();
      Get.back();
    } catch (e) {
      EasyLoading.showError('操作失败');
    }
  }
}

class AdminGoodsStockState {
  var list = [];
}
