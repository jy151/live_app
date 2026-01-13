import 'package:get/get.dart';
import 'package:live/api/admin/user.dart';
import 'package:live/utils/app_util.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class AdminController extends GetxController {
  var state = AdminState();

  @override
  void onInit() async {
    await getUserInfo();
    super.onInit();
  }

  getUserInfo() async {
    try {
      EasyLoading.show();
      var data = await UserApi.getUser();
      state.user = data;
      update();
      EasyLoading.dismiss();
    } catch (e) {
      showError(e, "获取用户信息失败");
    }
  }
}

class AdminState {
  var user = {};
}
