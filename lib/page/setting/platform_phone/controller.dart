import 'package:get/get.dart';
import 'package:live/api/store/common.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class PlatformPhoneController extends GetxController {
  var list = [];
  @override
  void onInit() {
    super.onInit();
    getMultiplePhone();
  }

  Future<void> getMultiplePhone() async {
    list = await CommonApi.getMultiplePhone();
    update();
  }

  void callPhone(item) {
    try {
      launchUrl(Uri.parse('tel:${item}'));
    } catch (e) {
      EasyLoading.showError('拨打电话失败');
    }
  }
}
