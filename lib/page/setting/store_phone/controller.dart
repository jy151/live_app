import 'package:get/get.dart';
import 'package:live/api/store/store.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class StorePhoneController extends GetxController {
  var list = [];
  @override
  void onInit() async {
    await getStorePhone();
    super.onInit();
  }

  Future<void> getStorePhone() async {
    list = await StoreApi.getStorePhone();
    update();
  }

  void callPhone(item) {
    try{
      launchUrl(Uri.parse('tel:${item}'));
    }catch(e){
    EasyLoading.showError('拨打电话失败');
    }
  
  }
}
