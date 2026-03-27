import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:live/api/admin/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/store.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AdminController extends GetxController {
  var state = AdminState();
  var logger = Logger();

  @override
  void onInit() async {
    await getStaffInfo();
    await getStaging();
    super.onInit();
  }

  Future<void> getStaging() async {
    try {
      EasyLoading.show();
      var data = await StoreApi.getStaging(is_manager: state.is_manager);
      state.data = data['statistics'];
      state.todayPrice = (data['todayPrice'] ?? 0).toString();
      logger.i(data);
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "获取用户信息失败");
    }
  }

  Future<void> getStaffInfo() async {
    try {
      EasyLoading.show();
      var data = await StoreApi.getStaffInfo();
      state.userInfo = data;
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "获取员工信息失败");
    }
  }

  void toStoreVerifyPoint() async {
    var data = await Get.toNamed(AppRouters.common_scanner);
    if (data == null) {
      return;
    }
    if (data.isEmpty) {
      return;
    }
    try {

      
      EasyLoading.show();
      var list = await StoreApi.getStoreVerifyPoint(
        type: 1,
        verify_code: data,
        code_type: 1,
      );
      var cart_ids = [];
      for (var item in list) {
        cart_ids.add(item['cart_id'][0]);
      }

      /// 获取第一个
      var oid = list[0]['id'];
      await StoreApi.writeoff(
        type: 1,
        oid: oid, 

      );
      EasyLoading.showToast("核销成功");
      await getStaging();
    } catch (e) {
      showError(e, "核销失败");
    }
  }

  void toOrderList() {
    Get.toNamed(AppRouters.admin_order_write_off, arguments: {'status': -1});
  }

  void toJfOrderList() {
    Get.toNamed(AppRouters.admin_order_write_off, arguments: {'status': -1, 'type': 4});
  }
}

class AdminState { 
  var data = [];
  var userInfo = {};

  var roles = {"9": "店长", "8": "店员"};

  get is_manager {
    return userInfo['role_name'] == "店长" ? 1 : 0;
  }

  var role = "9";

  var todayPrice = "0";

  var goodsList = [];
}
