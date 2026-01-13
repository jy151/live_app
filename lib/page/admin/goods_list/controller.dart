import 'package:get/get.dart';
import 'package:live/api/store/user.dart';

class AdminGoodsListController extends GetxController {
  @override
  void onInit() async {
    super.onInit();
  }
}

class AdminGoodsListState {
  var list = [];
  var page = 1;
  var limit = 10;
}
