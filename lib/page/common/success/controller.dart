import 'package:get/get.dart';

class SuccessController extends GetxController{
  String? title;
  String? label;

  @override
  void onInit() {
    title = Get.arguments['title'];
    label = Get.arguments['label'];
    update();

    // TODO: implement onInit
    super.onInit();
  }



}