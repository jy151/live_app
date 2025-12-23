import 'package:get/get.dart';

class LivePlayController extends GetxController {
  final state = LivePlayState();

  @override
  void onInit() {
    super.onInit();
    state.liveId = Get.arguments['id'];
    //jia'za
  }
}

class LivePlayState {
  int? liveId;
}
