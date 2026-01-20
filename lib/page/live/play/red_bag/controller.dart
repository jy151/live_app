import 'package:get/get.dart';
import 'package:live/api/store/live.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class RedBagController extends GetxController {
  final int id;

  bool isSuccess = false;
  String money = '';
  RedBagController({required this.id});

  @override
  void onInit() async {
    await getRedBag();
    super.onInit();
  }

  Future<void> getRedBag() async {
    try{
   var data = await LiveApi.grabRedEnvelopes(id);
      money = data['data'].toString();
      isSuccess = true;
      update();
    }catch(e){
      isSuccess = false;
      update();
    }
   
      
  }
}