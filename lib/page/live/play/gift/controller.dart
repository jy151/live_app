import 'package:get/get.dart';
import 'package:live/api/store/live.dart';

class LivePlayGiftController extends GetxController {
  final state = GiftState();

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> getGiftList() async {
    state.list = await LiveApi.getLiveGiftList();
  }

  void sendGift(item) {
    Get.back(result: item);
  }

  void selectGift(int index) {
    state.selectIndex = index;
    update();
  }

  Future<void> init() async {
    await getGiftList();
    state.selectIndex = -1;
    update();
  }
}

class GiftState {
  var list = [];
  var selectIndex = -1;
}
