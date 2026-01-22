import 'package:get/get.dart';
import 'package:live/api/store/user.dart';
import 'package:live/router/app_routers.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class CancelAccountController extends GetxController {
  bool? _agreedToPrivacy = false;

  String privacyPolicy = '';

  bool? get agreedToPrivacy => _agreedToPrivacy;

  @override
  void onInit() async {
    var data = await UserApi.getProtocol("cancel");
    privacyPolicy = data['content'];
    update(); 
    super.onInit();
  }

  /// 切换隐私协议同意状态
  void togglePrivacyAgreement(bool value) {
    _agreedToPrivacy = value;
    update();
  }

  /// 打开隐私协议
  void openPrivacyPolicy() {
    Get.snackbar('提示', '打开隐私协议');
  }

  /// 提交注销申请
  void submitCancellation() {
    if (_agreedToPrivacy != true) {
      EasyLoading.showError('请先同意隐私协议');
      return;
    }

    Get.toNamed('${Get.currentRoute}/confirm');
  }
}
