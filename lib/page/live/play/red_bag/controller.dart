import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:live/utils/app_util.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class RedBagController extends GetxController {
  final int id;

  bool isSuccess = false;
  String money = '';
  var status = -1;
  var title = '';
  Function(bool isSuccess) changeStatus;
  RedBagController({required this.id, required this.changeStatus});
 
  @override
  void onInit() async {
    super.onInit();
  }



  applyRedBag() async {
    try {
      var data = await LiveApi.grabRedEnvelopes(id);
      title = data['title'];
      money = data['money'].toString();
      isSuccess = true;
      status = 1;
      changeStatus(true);
      update();
    } catch (e) {
      isSuccess = false;
      changeStatus(false);
      update();
     
    }
  }

  @override
  void onClose() {
   
    super.onClose();
  }
}
