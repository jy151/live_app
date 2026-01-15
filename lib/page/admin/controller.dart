import 'package:get/get.dart';
import 'package:live/api/admin/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:live/api/store/store.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AdminController extends GetxController {
  var state = AdminState();

  @override
  void onInit() async {
    await getStaffInfo();
    super.onInit();
  }

  Future<void> getStaging() async {
    try {
      EasyLoading.show();
      var data = await StoreApi.getStaging(is_manager: state.is_manager);
      state.data = data['statistics'];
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
}

class AdminState {
  var data = {};
  var userInfo = {};

  var roles = {"9": "店长", "8": "店员"};

  get is_manager {
    return userInfo['role'] == 9 ? 1 : 0;
  }

  var role = "9";
}
